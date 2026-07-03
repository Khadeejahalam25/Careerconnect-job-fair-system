using System.Configuration;

namespace CareerConnect.Utils
{
    public static class GlobalConfig
    {
        public static string CnnString { get; private set; }
        public static User CurrentUser { get; set; }

        public static void InitializeConnections()
        {
            CnnString = ConfigurationManager.ConnectionStrings["CareerConnectDB"].ConnectionString;
        }
    }
} 