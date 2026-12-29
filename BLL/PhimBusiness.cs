using BLL.Interfaces;
using DAL;
using Model;

namespace BLL
{
    public class PhimBusiness : IPhimBusiness
    {
        private readonly IPhimRepository _res;

        public PhimBusiness(IPhimRepository res)
        {
            _res = res;
        }

        public int Create(PhimModel model)
        {
            Validate(model);
            return _res.Create(model);
        }

        public bool Update(PhimModel model)
        {
            if (model.MaPhim <= 0) throw new Exception("Mã phim không hợp lệ.");
            Validate(model);
            return _res.Update(model);
        }

        public bool Delete(int maPhim)
        {
            return _res.Delete(maPhim);
        }

        public PhimModel GetDatabyID(int maPhim)
        {
            return _res.GetDatabyID(maPhim);
        }

        public List<PhimModel> Search(int pageIndex, int pageSize, out long total, string tenPhim, string theLoai)
        {
            if (pageIndex < 1) pageIndex = 1;
            if (pageSize < 1) pageSize = 10;
            return _res.Search(pageIndex, pageSize, out total, tenPhim, theLoai);
        }

        private static void Validate(PhimModel model)
        {
            if (model == null) throw new Exception("Dữ liệu phim không được để trống.");
            if (string.IsNullOrWhiteSpace(model.TenPhim)) throw new Exception("Tên phim không được để trống.");
            if (string.IsNullOrWhiteSpace(model.TheLoai)) throw new Exception("Thể loại không được để trống.");
            if (string.IsNullOrWhiteSpace(model.XepHang)) throw new Exception("Xếp hạng không được để trống.");
            if (model.ThoiLuongPhut <= 0) throw new Exception("Thời lượng phải lớn hơn 0 phút.");
        }
    }
}