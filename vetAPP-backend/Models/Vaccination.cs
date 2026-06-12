namespace vetAPP.Models
{
    public class Vaccination
    {
        public int Id { get; set; }

        public int AnimalId { get; set; }

        public string VaccineName { get; set; }

        public DateTime ApplicationDate { get; set; }

        public DateTime NextDueDate { get; set; }
    }
}
