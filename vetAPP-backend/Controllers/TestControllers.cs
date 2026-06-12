using Microsoft.AspNetCore.Mvc;

namespace vetAPP.Controllers
{

    [ApiController]
    [Route("api/test")]
    public class TestController : ControllerBase
    {
        [HttpGet]
        public IActionResult Get()
        {
            return Ok("API çalışıyor!");
        }
    }
}
