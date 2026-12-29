namespace Model
{
    // Tên thuộc tính trùng tên cột trong bảng Phim để ConvertTo<T>() tự ánh xạ
    public class PhimModel
    {
        public int MaPhim { get; set; }
        public string TenPhim { get; set; }
        public string TheLoai { get; set; }
        public int ThoiLuongPhut { get; set; }
        public string XepHang { get; set; }
        public bool DangChieu { get; set; }
    }
}