using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace DAL.Helper
{
    public class DatabaseHelper : IDatabaseHelper
    {
        private readonly string _connectionString;

        public DatabaseHelper(IConfiguration configuration)
        {
            _connectionString = configuration["ConnectionStrings:DefaultConnection"];
        }

        public DataTable ExecuteSProcedureReturnDataTable(out string msgError, string sprocedureName, params object[] paramObjects)
        {
            msgError = "";
            var table = new DataTable();
            try
            {
                using var connection = new SqlConnection(_connectionString);
                using var cmd = CreateCommand(connection, sprocedureName, paramObjects);
                using var adapter = new SqlDataAdapter(cmd);
                adapter.Fill(table);
                return table;
            }
            catch (Exception ex)
            {
                msgError = ex.Message;
                return null;
            }
        }

        public object ExecuteScalarSProcedureWithTransaction(out string msgError, string sprocedureName, params object[] paramObjects)
        {
            msgError = "";
            try
            {
                using var connection = new SqlConnection(_connectionString);
                connection.Open();
                using var transaction = connection.BeginTransaction();
                try
                {
                    using var cmd = CreateCommand(connection, sprocedureName, paramObjects);
                    cmd.Transaction = transaction;
                    var result = cmd.ExecuteScalar();
                    transaction.Commit();
                    return result;
                }
                catch
                {
                    transaction.Rollback();
                    throw;
                }
            }
            catch (Exception ex)
            {
                msgError = ex.Message;
                return null;
            }
        }

        private static SqlCommand CreateCommand(SqlConnection connection, string sprocedureName, object[] paramObjects)
        {
            var cmd = new SqlCommand(sprocedureName, connection) { CommandType = CommandType.StoredProcedure };
            for (int i = 0; i + 1 < paramObjects.Length; i += 2)
            {
                string name = Convert.ToString(paramObjects[i]);
                object value = paramObjects[i + 1] ?? DBNull.Value;
                if (name.Contains("json", StringComparison.OrdinalIgnoreCase))
                    cmd.Parameters.Add(new SqlParameter(name, SqlDbType.NVarChar, -1) { Value = value });
                else
                    cmd.Parameters.AddWithValue(name, value);
            }
            return cmd;
        }
    }
}