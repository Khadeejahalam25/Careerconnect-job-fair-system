using CareerConnect.Forms;
using System;
using System.Windows.Forms;

namespace CareerConnect
{
    internal static class Program
    {
        /// <summary>
        /// The main entry point for the application.
        /// </summary>
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            
            // Initialize global configuration
            Utils.GlobalConfig.InitializeConnections();
            
            // Start with login form
            Application.Run(new LoginForm());
        }
    }
} 