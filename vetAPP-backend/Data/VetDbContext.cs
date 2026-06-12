using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;
using vetAPP.Models;
namespace vetAPP.Data
{
    public class VetDbContext : DbContext
    {
        public VetDbContext(DbContextOptions<VetDbContext> options)
            : base(options)
        {
        }

        public DbSet<Animal> Animals { get; set; }
        public DbSet<Owner> Owners { get; set; }
    }
}