using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Threading.Tasks;
using vetAPP.Data;
using vetAPP.Models;

namespace vetAPP.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AnimalsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public AnimalsController(AppDbContext context)
        {
            _context = context;
        }

        // Tüm hayvanları listeler (Randevu sayfasındaki menüyü dolduracak uç nokta)
        [HttpGet]
        public async Task<IActionResult> GetAnimals()
        {
            var animals = await _context.Animals.ToListAsync();
            return Ok(animals);
        }

        // Yeni hayvan kaydeder
        [HttpPost]
        public async Task<IActionResult> AddAnimal([FromBody] Animal animal)
        {
            if (animal == null)
            {
                return BadRequest("Gönderilen hayvan verisi boş olamaz.");
            }

            _context.Animals.Add(animal);
            await _context.SaveChangesAsync();

            // Yeni bir kaynak oluşturulduğunda HTTP 201 Created dönmek en doğru standarttır
            return CreatedAtAction(nameof(GetAnimals), new { id = animal.Id }, animal);
        }
    }
}
