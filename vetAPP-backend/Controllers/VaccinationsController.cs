using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Threading.Tasks;
using System.Linq;
using vetAPP.Data;
using vetAPP.Models;

namespace vetAPP.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class VaccinationsController : ControllerBase
    {
        private readonly AppDbContext _context;

        // Kurucu Metot (Constructor) burada başlayıp bitiyor.
        public VaccinationsController(AppDbContext context)
        {
            _context = context;
        } // <-- Parantez burayı kapatmalıydı, senin kodunda aşağı kaymıştı.

        // Tüm aşıları getiren veya hayvana göre filtreleyen metot
        [HttpGet]
        public async Task<IActionResult> GetVaccinations([FromQuery] int? animalId)
        {
            // Eğer Flutter belirli bir hayvana göre filtrelemek isterse (api/vaccinations?animalId=5)
            if (animalId.HasValue)
            {
                var filteredData = await _context.Vaccinations
                    .Where(x => x.AnimalId == animalId.Value)
                    .ToListAsync();
                return Ok(filteredData);
            }

            // Filtre yoksa tüm aşı geçmişini döner
            var allData = await _context.Vaccinations.ToListAsync();
            return Ok(allData);
        }

        // Flutter tarafında yeni bir aşı kaydı girmek istersen kullanabileceğin ek metot
        [HttpPost]
        public async Task<IActionResult> AddVaccination([FromBody] Vaccination vaccination)
        {
            if (vaccination == null)
            {
                return BadRequest("Aşı verisi boş olamaz.");
            }

            _context.Vaccinations.Add(vaccination);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetVaccinations), new { id = vaccination.Id }, vaccination);
        }
    }
}