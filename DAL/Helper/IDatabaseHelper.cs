using System.Data;

namespace DAL.Helper
{
    public interface IDatabaseHelper
    {
        /// <summary>Chạy stored procedure trả về bảng dữ liệu. msgError rỗng nếu thành công.</summary>
        /// <param name="paramObjects">Danh sách xen kẽ: tên tham số, giá trị, tên tham số, giá trị...</param>
        DataTable ExecuteSProcedureReturnDataTable(out string msgError, string sprocedureName, params object[] paramObjects);

        /// <summary>Chạy stored procedure trong transaction, trả về giá trị đầu tiên của kết quả (ExecuteScalar).</summary>
        object ExecuteScalarSProcedureWithTransaction(out string msgError, string sprocedureName, params object[] paramObjects);
    }
}