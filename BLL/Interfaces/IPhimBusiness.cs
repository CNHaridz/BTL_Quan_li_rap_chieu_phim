using Model;

namespace BLL.Interfaces
{
    public interface IPhimBusiness
    {
        int Create(PhimModel model);
        bool Update(PhimModel model);
        bool Delete(int maPhim);
        PhimModel GetDatabyID(int maPhim);
        List<PhimModel> Search(int pageIndex, int pageSize, out long total, string tenPhim, string theLoai);
    }
}