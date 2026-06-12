using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Threading.Tasks;
using System.Linq; // Select ve DTO dönüşü için gerekli
using vetAPP.Data;
using vetAPP.Models;
namespace vetAPP.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AppointmentsController : ControllerBase
    {
        private readonly AppDbContext _context;
        public AppointmentsController(AppDbContext context)
        {
            _context = context;
        }
        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var data = await _context.Appointments
                .Include(x => x.Animal)
                .Select(x => new
                {
                    id = x.Id,
                    appointmentDate = x.AppointmentDate.ToString("yyyy-MM-ddTHH:mm:ss"),
                    reason = x.Reason,
                    status = x.Status,
                    animalName = x.Animal != null ? x.Animal.Name : "Bilinmeyen Hayvan",
                    animalId = x.AnimalId
                })
                .ToListAsync();
            return Ok(data);
        }
        [HttpPost]
        public async Task<IActionResult> Create(Appointment appointment)
        {
            if (appointment == null)
            {
                return BadRequest("Randevu verisi boş olamaz.");
            }
            _context.Appointments.Add(appointment);
            await _context.SaveChangesAsync();
            return Ok(appointment);
        }
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var item = await _context.Appointments.FindAsync(id);
            if (item == null) return NotFound();
            _context.Appointments.Remove(item);
            await _context.SaveChangesAsync();
            return Ok();
        }
    }
}