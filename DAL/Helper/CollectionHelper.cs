using System.Data;
using Newtonsoft.Json;
using Newtonsoft.Json.Serialization;

namespace DAL
{
    public static class MessageConvert
    {
        private static readonly JsonSerializerSettings Settings = new JsonSerializerSettings
        {
            Formatting = Formatting.None,
            DateFormatHandling = DateFormatHandling.IsoDateFormat,
            NullValueHandling = NullValueHandling.Ignore,
            ContractResolver = new CamelCasePropertyNamesContractResolver()
        };

        public static string SerializeObject(this object obj)
        {
            return obj == null ? "" : JsonConvert.SerializeObject(obj, Settings);
        }

        public static object DeserializeObject(this string json, Type type)
        {
            return JsonConvert.DeserializeObject(json, type, Settings);
        }
    }

    public static class CollectionHelper
    {
        /// <summary>Chuyển DataTable thành danh sách đối tượng, ánh xạ theo tên cột = tên thuộc tính.</summary>
        public static IList<T> ConvertTo<T>(this DataTable table) where T : new()
        {
            var list = new List<T>();
            if (table == null) return list;

            var props = typeof(T).GetProperties()
                .Where(p => p.CanWrite)
                .ToDictionary(p => p.Name, StringComparer.OrdinalIgnoreCase);

            foreach (DataRow row in table.Rows)
            {
                var item = new T();
                foreach (DataColumn col in table.Columns)
                {
                    if (!props.TryGetValue(col.ColumnName, out var prop)) continue;
                    var value = row[col];
                    if (value == DBNull.Value) continue;

                    if (col.ColumnName.Contains("json", StringComparison.OrdinalIgnoreCase))
                    {
                        prop.SetValue(item, Convert.ToString(value).DeserializeObject(prop.PropertyType));
                    }
                    else
                    {
                        var type = Nullable.GetUnderlyingType(prop.PropertyType) ?? prop.PropertyType;
                        prop.SetValue(item, Convert.ChangeType(value, type));
                    }
                }
                list.Add(item);
            }
            return list;
        }
    }
}