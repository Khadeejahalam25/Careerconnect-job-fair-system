namespace CareerConnect.Utils
{
    public class User
    {
        public int UserID { get; set; }
        public string Email { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserRole { get; set; }
        public bool IsApproved { get; set; }
        public int? RoleID { get; set; }

        public string FullName
        {
            get { return $"{FirstName} {LastName}"; }
        }
    }
} 