using CareerConnect.Utils;
using System;
using System.Windows.Forms;

namespace CareerConnect.Forms
{
    public partial class RecruiterDashboard : Form
    {
        private Label lblWelcome;
        private Label lblName;
        private Label lblCompany;
        private Label lblCompanyName;
        private TabControl tabControl;
        private TabPage tabProfile;
        private TabPage tabJobPostings;
        private TabPage tabApplications;
        private TabPage tabInterviews;
        private TabPage tabEvents;
        private Button btnLogout;
        
        public RecruiterDashboard()
        {
            InitializeComponent();
            LoadUserData();
        }
        
        private void InitializeComponent()
        {
            // Form setup
            this.Text = "CareerConnect - Recruiter Dashboard";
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
            
            lblCompany = new Label
            {
                Text = "Company:",
                Font = new System.Drawing.Font("Microsoft Sans Serif", 10F, System.Drawing.FontStyle.Regular),
                AutoSize = true,
                Location = new System.Drawing.Point(300, 23)
            };
            
            lblCompanyName = new Label
            {
                Text = "",
                Font = new System.Drawing.Font("Microsoft Sans Serif", 10F, System.Drawing.FontStyle.Bold),
                AutoSize = true,
                Location = new System.Drawing.Point(380, 23)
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
            
            // Job Postings tab
            tabJobPostings = new TabPage
            {
                Text = "Job Postings",
                Padding = new Padding(10)
            };
            
            // Applications tab
            tabApplications = new TabPage
            {
                Text = "Applications",
                Padding = new Padding(10)
            };
            
            // Interviews tab
            tabInterviews = new TabPage
            {
                Text = "Interviews",
                Padding = new Padding(10)
            };
            
            // Events tab
            tabEvents = new TabPage
            {
                Text = "Events",
                Padding = new Padding(10)
            };
            
            // Add tabs to tab control
            tabControl.TabPages.Add(tabProfile);
            tabControl.TabPages.Add(tabJobPostings);
            tabControl.TabPages.Add(tabApplications);
            tabControl.TabPages.Add(tabInterviews);
            tabControl.TabPages.Add(tabEvents);
            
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
                lblCompany,
                lblCompanyName,
                tabControl,
                btnLogout
            });
            
            // Add placeholder message on each tab
            AddPlaceholderMessage(tabProfile, "Recruiter profile information will be displayed here.");
            AddPlaceholderMessage(tabJobPostings, "Manage your job postings here.");
            AddPlaceholderMessage(tabApplications, "Review student applications here.");
            AddPlaceholderMessage(tabInterviews, "Manage interviews here.");
            AddPlaceholderMessage(tabEvents, "Job fair events will be listed here.");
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
                    
                    // Get company information
                    var parameters = DatabaseHelper.CreateParameters(("@UserID", GlobalConfig.CurrentUser.UserID));
                    var userData = DatabaseHelper.ExecuteStoredProcedure("sp_GetUserProfile", parameters);
                    
                    if (userData.Rows.Count > 0)
                    {
                        lblCompanyName.Text = userData.Rows[0]["CompanyName"].ToString();
                    }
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