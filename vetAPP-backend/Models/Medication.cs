namespace vetAPP.Models
{
    public class Medication
    {
        public int Id { get; set; }

        public int AnimalId { get; set; }

        public string MedicineName { get; set; }

        public string Dosage { get; set; }

        public DateTime StartDate { get; set; }

        public DateTime EndDate { get; set; }
    }
}
