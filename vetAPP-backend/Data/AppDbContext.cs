
    using global::vetAPP.Models;
    using Microsoft.EntityFrameworkCore;
    using vetAPP.Models;
    namespace vetAPP.Data
    {
        public class AppDbContext : DbContext
        {
            public AppDbContext(DbContextOptions<AppDbContext> options)
                : base(options)
            {
            }
            public DbSet<Animal> Animals { get; set; }
            public DbSet<Owner> Owners { get; set; }
            public DbSet<Appointment> Appointments { get; set; }
            public DbSet<Vaccination> Vaccinations { get; set; }
    }
    }

