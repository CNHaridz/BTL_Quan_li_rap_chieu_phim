/* =====================================================================
   CinemaBooking - Thiết kế cơ sở dữ liệu (SQL Server), đặt tên tiếng Việt
   Gồm: tạo DB, bảng, khóa, ràng buộc, index chống trùng ghế, view, dữ liệu mẫu
   ===================================================================== */
IF DB_ID(N'CinemaBooking') IS NULL
    CREATE DATABASE RapChieuPhim;
GO
USE RapChieuPhim;
GO

/* ---------- 1. Danh mục ---------- */
CREATE TABLE Phim (
    MaPhim         INT IDENTITY(1,1) CONSTRAINT PK_Phim PRIMARY KEY,
    TenPhim        NVARCHAR(200) NOT NULL,
    TheLoai        NVARCHAR(100) NOT NULL,
    ThoiLuongPhut  INT           NOT NULL CONSTRAINT CK_Phim_ThoiLuong CHECK (ThoiLuongPhut > 0),
    XepHang        NVARCHAR(10)  NOT NULL CONSTRAINT CK_Phim_XepHang CHECK (XepHang IN (N'P', N'T13', N'T16', N'T18')),
    DangChieu      BIT           NOT NULL CONSTRAINT DF_Phim_DangChieu DEFAULT 1
);

CREATE TABLE PhongChieu (
    MaPhong   INT IDENTITY(1,1) CONSTRAINT PK_PhongChieu PRIMARY KEY,
    TenPhong  NVARCHAR(50) NOT NULL CONSTRAINT UQ_PhongChieu_Ten UNIQUE
);

CREATE TABLE Ghe (
    MaGhe     INT IDENTITY(1,1) CONSTRAINT PK_Ghe PRIMARY KEY,
    MaPhong   INT          NOT NULL CONSTRAINT FK_Ghe_PhongChieu REFERENCES PhongChieu(MaPhong),
    Hang      NVARCHAR(2)  NOT NULL,
    SoGhe     INT          NOT NULL CONSTRAINT CK_Ghe_SoGhe CHECK (SoGhe > 0),
    LoaiGhe   NVARCHAR(20) NOT NULL CONSTRAINT DF_Ghe_LoaiGhe DEFAULT N'Thuong'
                           CONSTRAINT CK_Ghe_LoaiGhe CHECK (LoaiGhe IN (N'Thuong', N'VIP', N'Doi')),
    CONSTRAINT UQ_Ghe_ViTri UNIQUE (MaPhong, Hang, SoGhe)
);

CREATE TABLE SuatChieu (
    MaSuat     INT IDENTITY(1,1) CONSTRAINT PK_SuatChieu PRIMARY KEY,
    MaPhim     INT           NOT NULL CONSTRAINT FK_SuatChieu_Phim REFERENCES Phim(MaPhim),
    MaPhong    INT           NOT NULL CONSTRAINT FK_SuatChieu_PhongChieu REFERENCES PhongChieu(MaPhong),
    GioBatDau  DATETIME2(0)  NOT NULL,
    GiaCoBan   DECIMAL(18,2) NOT NULL CONSTRAINT CK_SuatChieu_Gia CHECK (GiaCoBan >= 0),
    DaHuy      BIT           NOT NULL CONSTRAINT DF_SuatChieu_DaHuy DEFAULT 0,
    -- một phòng không có hai suất bắt đầu cùng giờ
    CONSTRAINT UQ_SuatChieu_Phong_Gio UNIQUE (MaPhong, GioBatDau)
);
CREATE INDEX IX_SuatChieu_Phim_Gio ON SuatChieu(MaPhim, GioBatDau);

/* ---------- 2. Người dùng ---------- */
CREATE TABLE KhachHang (
    MaKhachHang    INT IDENTITY(1,1) CONSTRAINT PK_KhachHang PRIMARY KEY,
    HoTen          NVARCHAR(100) NOT NULL,
    SoDienThoai    VARCHAR(15)   NULL,
    Email          NVARCHAR(150) NOT NULL CONSTRAINT UQ_KhachHang_Email UNIQUE,
    MatKhauMaHoa   NVARCHAR(255) NOT NULL,
    NgayTao        DATETIME2(0)  NOT NULL CONSTRAINT DF_KhachHang_NgayTao DEFAULT SYSUTCDATETIME()
);

CREATE TABLE NhanVien (
    MaNhanVien     INT IDENTITY(1,1) CONSTRAINT PK_NhanVien PRIMARY KEY,
    HoTen          NVARCHAR(100) NOT NULL,
    TenDangNhap    NVARCHAR(50)  NOT NULL CONSTRAINT UQ_NhanVien_TenDangNhap UNIQUE,
    MatKhauMaHoa   NVARCHAR(255) NOT NULL,
    VaiTro         NVARCHAR(20)  NOT NULL CONSTRAINT CK_NhanVien_VaiTro CHECK (VaiTro IN (N'Admin', N'NhanVienBanVe')),
    HoatDong       BIT           NOT NULL CONSTRAINT DF_NhanVien_HoatDong DEFAULT 1
);

CREATE TABLE KhuyenMai (
    MaKhuyenMai    INT IDENTITY(1,1) CONSTRAINT PK_KhuyenMai PRIMARY KEY,
    MaCode         NVARCHAR(30) NOT NULL CONSTRAINT UQ_KhuyenMai_MaCode UNIQUE,
    PhanTramGiam   DECIMAL(5,2) NOT NULL CONSTRAINT CK_KhuyenMai_PhanTram CHECK (PhanTramGiam > 0 AND PhanTramGiam <= 100),
    NgayBatDau     DATE         NOT NULL,
    NgayKetThuc    DATE         NOT NULL,
    CONSTRAINT CK_KhuyenMai_Ngay CHECK (NgayKetThuc >= NgayBatDau)
);

/* ---------- 3. Giao dịch ---------- */
-- Giữ ghế tạm thời (giữ 5 phút)
CREATE TABLE GiuGhe (
    MaGiuGhe     INT IDENTITY(1,1) CONSTRAINT PK_GiuGhe PRIMARY KEY,
    MaSuat       INT          NOT NULL CONSTRAINT FK_GiuGhe_SuatChieu REFERENCES SuatChieu(MaSuat),
    MaGhe        INT          NOT NULL CONSTRAINT FK_GiuGhe_Ghe REFERENCES Ghe(MaGhe),
    MaKhachHang  INT          NOT NULL CONSTRAINT FK_GiuGhe_KhachHang REFERENCES KhachHang(MaKhachHang),
    NgayTao      DATETIME2(0) NOT NULL CONSTRAINT DF_GiuGhe_NgayTao DEFAULT SYSUTCDATETIME(),
    HetHanLuc    DATETIME2(0) NOT NULL,
    TrangThai    NVARCHAR(10) NOT NULL CONSTRAINT DF_GiuGhe_TrangThai DEFAULT N'DangGiu'
                              CONSTRAINT CK_GiuGhe_TrangThai CHECK (TrangThai IN (N'DangGiu', N'DaXacNhan', N'HetHan'))
);
-- Một ghế trong một suất chỉ có tối đa 1 bản ghi đang giữ => chống đặt trùng khi đồng thời cao
CREATE UNIQUE INDEX UX_GiuGhe_DangGiu ON GiuGhe(MaSuat, MaGhe) WHERE TrangThai = N'DangGiu';

CREATE TABLE HoaDon (
    MaHoaDon     INT IDENTITY(1,1) CONSTRAINT PK_HoaDon PRIMARY KEY,
    MaKhachHang  INT           NULL CONSTRAINT FK_HoaDon_KhachHang REFERENCES KhachHang(MaKhachHang),  -- NULL: khách mua tại quầy
    MaNhanVien   INT           NULL CONSTRAINT FK_HoaDon_NhanVien REFERENCES NhanVien(MaNhanVien),     -- NULL: đặt online
    MaKhuyenMai  INT           NULL CONSTRAINT FK_HoaDon_KhuyenMai REFERENCES KhuyenMai(MaKhuyenMai),
    NgayTao      DATETIME2(0)  NOT NULL CONSTRAINT DF_HoaDon_NgayTao DEFAULT SYSUTCDATETIME(),
    TongTien     DECIMAL(18,2) NOT NULL CONSTRAINT CK_HoaDon_TongTien CHECK (TongTien >= 0),
    TrangThai    NVARCHAR(15)  NOT NULL CONSTRAINT DF_HoaDon_TrangThai DEFAULT N'DaThanhToan'
                               CONSTRAINT CK_HoaDon_TrangThai CHECK (TrangThai IN (N'DaThanhToan', N'DaHoan'))
);
CREATE INDEX IX_HoaDon_KhachHang ON HoaDon(MaKhachHang);

CREATE TABLE Ve (
    MaVe              INT IDENTITY(1,1) CONSTRAINT PK_Ve PRIMARY KEY,
    MaHoaDon          INT           NOT NULL CONSTRAINT FK_Ve_HoaDon REFERENCES HoaDon(MaHoaDon),
    MaSuat            INT           NOT NULL CONSTRAINT FK_Ve_SuatChieu REFERENCES SuatChieu(MaSuat),
    MaGhe             INT           NOT NULL CONSTRAINT FK_Ve_Ghe REFERENCES Ghe(MaGhe),
    GiaVe             DECIMAL(18,2) NOT NULL CONSTRAINT CK_Ve_GiaVe CHECK (GiaVe >= 0),
    MaQR              NVARCHAR(100) NOT NULL CONSTRAINT UQ_Ve_MaQR UNIQUE,
    TrangThai         NVARCHAR(10)  NOT NULL CONSTRAINT DF_Ve_TrangThai DEFAULT N'HopLe'
                                    CONSTRAINT CK_Ve_TrangThai CHECK (TrangThai IN (N'HopLe', N'DaSuDung', N'DaHoan')),
    ThoiGianCheckIn   DATETIME2(0)  NULL
);
-- Ghế đã bán thì không bán lại (vé đã hoàn thì giải phóng ghế)
CREATE UNIQUE INDEX UX_Ve_Ghe ON Ve(MaSuat, MaGhe) WHERE TrangThai <> N'DaHoan';
CREATE INDEX IX_Ve_HoaDon ON Ve(MaHoaDon);

CREATE TABLE ThanhToan (
    MaThanhToan    INT IDENTITY(1,1) CONSTRAINT PK_ThanhToan PRIMARY KEY,
    MaHoaDon       INT           NOT NULL CONSTRAINT FK_ThanhToan_HoaDon REFERENCES HoaDon(MaHoaDon),
    PhuongThuc     NVARCHAR(20)  NOT NULL CONSTRAINT CK_ThanhToan_PhuongThuc CHECK (PhuongThuc IN (N'TienMat', N'The', N'Momo', N'VNPay')),
    SoTien         DECIMAL(18,2) NOT NULL CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien >= 0),
    NgayThanhToan  DATETIME2(0)  NOT NULL CONSTRAINT DF_ThanhToan_Ngay DEFAULT SYSUTCDATETIME()
);
GO

/* ---------- 4. View báo cáo doanh thu ---------- */
CREATE VIEW vw_DoanhThuTheoPhim AS
SELECT p.MaPhim, p.TenPhim,
       COUNT(v.MaVe) AS SoVeBan,
       SUM(v.GiaVe)  AS DoanhThu
FROM Ve v
JOIN SuatChieu s ON s.MaSuat = v.MaSuat
JOIN Phim p      ON p.MaPhim = s.MaPhim
WHERE v.TrangThai <> N'DaHoan'
GROUP BY p.MaPhim, p.TenPhim;
GO

CREATE VIEW vw_DoanhThuTheoSuat AS
SELECT s.MaSuat, p.TenPhim, pc.TenPhong, s.GioBatDau,
       COUNT(v.MaVe) AS SoVeBan,
       ISNULL(SUM(v.GiaVe), 0) AS DoanhThu
FROM SuatChieu s
JOIN Phim p         ON p.MaPhim = s.MaPhim
JOIN PhongChieu pc  ON pc.MaPhong = s.MaPhong
LEFT JOIN Ve v      ON v.MaSuat = s.MaSuat AND v.TrangThai <> N'DaHoan'
GROUP BY s.MaSuat, p.TenPhim, pc.TenPhong, s.GioBatDau;
GO

/* ---------- 5. Dữ liệu mẫu ---------- */
INSERT INTO Phim (TenPhim, TheLoai, ThoiLuongPhut, XepHang) VALUES
 (N'Mai', N'Tâm lý', 131, N'T18'),
 (N'Đào, phở và piano', N'Lịch sử', 100, N'P'),
 (N'Kung Fu Panda 4', N'Hoạt hình', 94, N'P');

INSERT INTO PhongChieu (TenPhong) VALUES (N'Phòng 1'), (N'Phòng 2');

-- Phòng 1: 3 hàng (A-C) x 5 ghế; hàng C là VIP
INSERT INTO Ghe (MaPhong, Hang, SoGhe, LoaiGhe)
SELECT 1, h.Hang, n.SoGhe, CASE WHEN h.Hang = N'C' THEN N'VIP' ELSE N'Thuong' END
FROM (VALUES (N'A'), (N'B'), (N'C')) h(Hang)
CROSS JOIN (VALUES (1), (2), (3), (4), (5)) n(SoGhe);

INSERT INTO SuatChieu (MaPhim, MaPhong, GioBatDau, GiaCoBan) VALUES
 (1, 1, '2026-12-12 18:30', 90000),
 (3, 1, '2026-12-12 21:00', 80000);

INSERT INTO NhanVien (HoTen, TenDangNhap, MatKhauMaHoa, VaiTro) VALUES
 (N'Quản trị viên', N'admin', N'<hash>', N'Admin'),
 (N'Nhân viên bán vé', N'nv01', N'<hash>', N'NhanVienBanVe');

INSERT INTO KhachHang (HoTen, SoDienThoai, Email, MatKhauMaHoa) VALUES
 (N'Nguyễn Văn A', '0900000001', N'a@example.com', N'<hash>');

INSERT INTO KhuyenMai (MaCode, PhanTramGiam, NgayBatDau, NgayKetThuc) VALUES
 (N'GIAMSINHVIEN', 10, '2026-12-01', '2026-12-31');
GO

/* ---------- 6. Truy vấn kiểm tra ---------- */
-- Ghế còn trống của suất 1 (chưa bán và không bị giữ còn hạn)
SELECT g.MaGhe, g.Hang, g.SoGhe, g.LoaiGhe
FROM Ghe g
JOIN SuatChieu s ON s.MaPhong = g.MaPhong AND s.MaSuat = 1
WHERE NOT EXISTS (SELECT 1 FROM Ve v
                  WHERE v.MaSuat = s.MaSuat AND v.MaGhe = g.MaGhe AND v.TrangThai <> N'DaHoan')
  AND NOT EXISTS (SELECT 1 FROM GiuGhe k
                  WHERE k.MaSuat = s.MaSuat AND k.MaGhe = g.MaGhe
                    AND k.TrangThai = N'DangGiu' AND k.HetHanLuc > SYSUTCDATETIME());

CREATE OR ALTER PROCEDURE sp_phim_get_by_id
    @MaPhim INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaPhim, TenPhim, TheLoai, ThoiLuongPhut, XepHang, DangChieu
    FROM Phim
    WHERE MaPhim = @MaPhim;
END
GO

CREATE OR ALTER PROCEDURE sp_phim_search
    @page_index INT,
    @page_size  INT,
    @TenPhim    NVARCHAR(200) = N'',
    @TheLoai    NVARCHAR(100) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT_BIG(*) OVER () AS RecordCount,
           MaPhim, TenPhim, TheLoai, ThoiLuongPhut, XepHang, DangChieu
    FROM Phim
    WHERE (@TenPhim = N'' OR TenPhim LIKE N'%' + @TenPhim + N'%')
      AND (@TheLoai = N'' OR TheLoai LIKE N'%' + @TheLoai + N'%')
    ORDER BY MaPhim
    OFFSET (@page_index - 1) * @page_size ROWS
    FETCH NEXT @page_size ROWS ONLY;
END
GO

CREATE OR ALTER PROCEDURE sp_phim_create
    @TenPhim        NVARCHAR(200),
    @TheLoai        NVARCHAR(100),
    @ThoiLuongPhut  INT,
    @XepHang        NVARCHAR(10),
    @DangChieu      BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Phim (TenPhim, TheLoai, ThoiLuongPhut, XepHang, DangChieu)
    VALUES (@TenPhim, @TheLoai, @ThoiLuongPhut, @XepHang, @DangChieu);

    SELECT CAST(SCOPE_IDENTITY() AS INT);   -- trả về MaPhim vừa tạo
END
GO

CREATE OR ALTER PROCEDURE sp_phim_update
    @MaPhim         INT,
    @TenPhim        NVARCHAR(200),
    @TheLoai        NVARCHAR(100),
    @ThoiLuongPhut  INT,
    @XepHang        NVARCHAR(10),
    @DangChieu      BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Phim
    SET TenPhim = @TenPhim,
        TheLoai = @TheLoai,
        ThoiLuongPhut = @ThoiLuongPhut,
        XepHang = @XepHang,
        DangChieu = @DangChieu
    WHERE MaPhim = @MaPhim;

    SELECT @@ROWCOUNT;   -- 0 nghĩa là không tìm thấy phim
END
GO

CREATE OR ALTER PROCEDURE sp_phim_delete
    @MaPhim INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM SuatChieu WHERE MaPhim = @MaPhim)
        THROW 50001, N'Không thể xóa: phim đã có suất chiếu.', 1;

    DELETE FROM Phim WHERE MaPhim = @MaPhim;
    SELECT @@ROWCOUNT;
END
GO