using BLL;
using BLL.Interfaces;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class PhimController : ControllerBase
    {
        private readonly IPhimBusiness _phimBusiness;

        public PhimController(IPhimBusiness phimBusiness)
        {
            _phimBusiness = phimBusiness;
        }

        [Route("create-phim")]
        [HttpPost]
        public IActionResult Create([FromBody] PhimModel model)
        {
            model.MaPhim = _phimBusiness.Create(model);
            return Ok(model);
        }

        [Route("update-phim")]
        [HttpPost]
        public IActionResult Update([FromBody] PhimModel model)
        {
            if (!_phimBusiness.Update(model))
                return NotFound(new { message = "Không tìm thấy phim." });
            return Ok(model);
        }

        [Route("get-by-id/{id}")]
        [HttpGet]
        public IActionResult GetDatabyID(int id)
        {
            var phim = _phimBusiness.GetDatabyID(id);
            if (phim == null) return NotFound(new { message = "Không tìm thấy phim." });
            return Ok(phim);
        }

        [Route("delete/{id}")]
        [HttpDelete]
        public IActionResult Delete(int id)
        {
            if (!_phimBusiness.Delete(id))
                return NotFound(new { message = "Không tìm thấy phim." });
            return Ok();
        }

        // Body ví dụ: { "page": 1, "pageSize": 10, "tenPhim": "avatar", "theLoai": "" }
        [Route("search")]
        [HttpPost]
        public ResponseModel Search([FromBody] Dictionary<string, object> formData)
        {
            int page = GetInt(formData, "page", 1);
            int pageSize = GetInt(formData, "pageSize", 10);
            string tenPhim = GetString(formData, "tenPhim");
            string theLoai = GetString(formData, "theLoai");

            var data = _phimBusiness.Search(page, pageSize, out long total, tenPhim, theLoai);
            return new ResponseModel
            {
                TotalItems = total,
                Page = page,
                PageSize = pageSize,
                Data = data
            };
        }

        private static string GetString(Dictionary<string, object> d, string key)
        {
            return d != null && d.TryGetValue(key, out var v) ? Convert.ToString(v) ?? "" : "";
        }

        private static int GetInt(Dictionary<string, object> d, string key, int defaultValue)
        {
            return d != null && d.TryGetValue(key, out var v) && int.TryParse(Convert.ToString(v), out var n) ? n : defaultValue;
        }
    }
}