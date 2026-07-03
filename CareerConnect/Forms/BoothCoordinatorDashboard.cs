using CareerConnect.Utils;
using System;
using System.Windows.Forms;

namespace CareerConnect.Forms
{
    public partial class BoothCoordinatorDashboard : Form
    {
        private Label lblWelcome;
        private Label lblName;
        private TabControl tabControl;
        private TabPage tabProfile;
        private TabPage tabAssignedBooths;
        private TabPage tabEvents;
        private TabPage tabCheckIns;
        private Button btnLogout;
        
        public BoothCoordinatorDashboard()
        {
            InitializeComponent();
            LoadUserData();
        }
        
        private void InitializeComponent()
        {
            // Form setup
            this.Text = "CareerConnect - Booth Coordinator Dashboard";
            this.Width = 800;
            this.Height = 600;
            this.FormBorderStyle = FormBorderStyle.FixedSingle;
            this.MaximizeBox = false;
            this.StartPosition = FormStartPosition.CenterScreen;
            
            // Welcome labels
            lblWelcome = new Label
            {
                Text = "Welcome,",
                Font = new System.Drawing.Font("Microsoft Sans Serif", 14F, System.Drawing.FontStyle.Regular),
                AutoSize = true,
                Location = new System.Drawing.Point(20, 20)
            };
            
            lblName = new Label
            {
                Text = "",
                Font = new System.Drawing.Font("Microsoft Sans Serif", 14F, System.Drawing.FontStyle.Bold),
                AutoSize = true,
                Location = new System.Drawing.Point(110, 20)
            };
            
            // Tab control
            tabControl = new TabControl
            {
                Location = new System.Drawing.Point(20, 60),
                Width = 750,
                Height = 450,
                Appearance = TabAppearance.FlatButtons
            };
            
            // Profile tab
            tabProfile = new TabPage
            {
                Text = "My Profile",
                Padding = new Padding(10)
            };
            
            // Assigned Booths tab
            tabAssignedBooths = new TabPage
            {
                Text = "Assigned Booths",
                Padding = new Padding(10)
            };
            
            // Events tab
            tabEvents = new TabPage
            {
                Text = "Job Fairs",
                Padding = new Padding(10)
            };
            
            // Check-Ins tab
            tabCheckIns = new TabPage
            {
                Text = "Booth Check-Ins",
                Padding = new Padding(10)
            };
            
            // Add tabs to tab control
            tabControl.TabPages.Add(tabProfile);
            tabControl.TabPages.Add(tabAssignedBooths);
            tabControl.TabPages.Add(tabEvents);
            tabControl.TabPages.Add(tabCheckIns);
            
            // Logout button
            btnLogout = new Button
            {
                Text = "Logout",
                Location = new System.Drawing.Point(670, 20),
                Width = 100,
                Height = 30
            };
            btnLogout.Click += BtnLogout_Click;
            
            // Add all controls to form
            this.Controls.AddRange(new Control[] {
                lblWelcome,
                lblName,
                tabControl,
                btnLogout
            });
            
            // Add placeholder message on each tab
            AddPlaceholderMessage(tabProfile, "Booth coordinator profile information will be displayed here.");
            AddPlaceholderMessage(tabAssignedBooths, "Booths assigned to you will be displayed here.");
            AddPlaceholderMessage(tabEvents, "Job fair events will be listed here.");
            AddPlaceholderMessage(tabCheckIns, "Booth check-in management will be available here.");
        }
        
        private void AddPlaceholderMessage(TabPage tab, string message)
        {
            Label placeholder = new Label
            {
                Text = message,
                AutoSize = true,
                Font = new System.Drawing.Font("Microsoft Sans Serif", 10F, System.Drawing.FontStyle.Italic),
                Location = new System.Drawing.Point(50, 50)
            };
            
            tab.Controls.Add(placeholder);
        }
        
        private void LoadUserData()
        {
            try
            {
                // Display user name from global current user
                if (GlobalConfig.CurrentUser != null)
                {
                    lblName.Text = GlobalConfig.CurrentUser.FullName;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error loading user data: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void BtnLogout_Click(object sender, EventArgs e)
        {
            // Clear current user
            GlobalConfig.CurrentUser = null;
            
            // Return to login form
            LoginForm loginForm = new LoginForm();
            this.Hide();
            loginForm.FormClosed += (s, args) => this.Close();
            loginForm.Show();
        }
    }
} 