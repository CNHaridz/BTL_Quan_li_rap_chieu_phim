using DAL.Helper;
using Model;

namespace DAL
{
    public class PhimRepository : IPhimRepository
    {
        private readonly IDatabaseHelper _dbHelper;

        public PhimRepository(IDatabaseHelper dbHelper)
        {
            _dbHelper = dbHelper;
        }

        public int Create(PhimModel model)
        {
            var result = _dbHelper.ExecuteScalarSProcedureWithTransaction(out string msgError, "sp_phim_create",
                "@TenPhim", model.TenPhim,
                "@TheLoai", model.TheLoai,
                "@ThoiLuongPhut", model.ThoiLuongPhut,
                "@XepHang", model.XepHang,
                "@DangChieu", model.DangChieu);
            if (!string.IsNullOrEmpty(msgError)) throw new Exception(msgError);
            return Convert.ToInt32(result);   // MaPhim vừa tạo
        }

        public bool Update(PhimModel model)
        {
            var result = _dbHelper.ExecuteScalarSProcedureWithTransaction(out string msgError, "sp_phim_update",
                "@MaPhim", model.MaPhim,
                "@TenPhim", model.TenPhim,
                "@TheLoai", model.TheLoai,
                "@ThoiLuongPhut", model.ThoiLuongPhut,
                "@XepHang", model.XepHang,
                "@DangChieu", model.DangChieu);
            if (!string.IsNullOrEmpty(msgError)) throw new Exception(msgError);
            return Convert.ToInt32(result) > 0;   // số dòng bị ảnh hưởng
        }

        public bool Delete(int maPhim)
        {
            var result = _dbHelper.ExecuteScalarSProcedureWithTransaction(out string msgError, "sp_phim_delete",
                "@MaPhim", maPhim);
            if (!string.IsNullOrEmpty(msgError)) throw new Exception(msgError);
            return Convert.ToInt32(result) > 0;
        }

        public PhimModel GetDatabyID(int maPhim)
        {
            var dt = _dbHelper.ExecuteSProcedureReturnDataTable(out string msgError, "sp_phim_get_by_id",
                "@MaPhim", maPhim);
            if (!string.IsNullOrEmpty(msgError)) throw new Exception(msgError);
            return dt.ConvertTo<PhimModel>().FirstOrDefault();
        }

        public List<PhimModel> Search(int pageIndex, int pageSize, out long total, string tenPhim, string theLoai)
        {
            total = 0;
            var dt = _dbHelper.ExecuteSProcedureReturnDataTable(out string msgError, "sp_phim_search",
                "@page_index", pageIndex,
                "@page_size", pageSize,
                "@TenPhim", tenPhim ?? "",
                "@TheLoai", theLoai ?? "");
            if (!string.IsNullOrEmpty(msgError)) throw new Exception(msgError);
            if (dt.Rows.Count > 0) total = Convert.ToInt64(dt.Rows[0]["RecordCount"]);
            return dt.ConvertTo<PhimModel>().ToList();
        }
    }
}