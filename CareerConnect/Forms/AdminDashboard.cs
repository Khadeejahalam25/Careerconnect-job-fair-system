using CareerConnect.Utils;
using System;
using System.Data;
using System.Windows.Forms;

namespace CareerConnect.Forms
{
    public partial class AdminDashboard : Form
    {
        private Label lblWelcome;
        private Label lblName;
        private TabControl tabControl;
        private TabPage tabApprovals;
        private TabPage tabEvents;
        private TabPage tabCompanies;
        private TabPage tabReports;
        private Button btnLogout;
        
        // Approvals tab controls
        private DataGridView dgvPendingApprovals;
        private Button btnApprove;
        private Button btnReject;
        
        public AdminDashboard()
        {
            InitializeComponent();
            LoadUserData();
            LoadPendingApprovals();
        }
        
        private void InitializeComponent()
        {
            // Form setup
            this.Text = "CareerConnect - Admin Dashboard";
            this.Width = 900;
            this.Height = 700;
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
                Width = 850,
                Height = 550,
                Appearance = TabAppearance.FlatButtons
            };
            
            // Approvals tab
            tabApprovals = new TabPage
            {
                Text = "Pending Approvals",
                Padding = new Padding(10)
            };
            
            // Events tab
            tabEvents = new TabPage
            {
                Text = "Event Management",
                Padding = new Padding(10)
            };
            
            // Companies tab
            tabCompanies = new TabPage
            {
                Text = "Companies",
                Padding = new Padding(10)
            };
            
            // Reports tab
            tabReports = new TabPage
            {
                Text = "Reports",
                Padding = new Padding(10)
            };
            
            // Setup approvals tab
            dgvPendingApprovals = new DataGridView
            {
                Location = new System.Drawing.Point(10, 10),
                Width = 820,
                Height = 450,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                ReadOnly = true,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                RowHeadersVisible = false
            };
            
            btnApprove = new Button
            {
                Text = "Approve Selected",
                Location = new System.Drawing.Point(560, 470),
                Width = 120,
                Height = 30
            };
            btnApprove.Click += BtnApprove_Click;
            
            btnReject = new Button
            {
                Text = "Reject Selected",
                Location = new System.Drawing.Point(700, 470),
                Width = 120,
                Height = 30
            };
            btnReject.Click += BtnReject_Click;
            
            tabApprovals.Controls.AddRange(new Control[] {
                dgvPendingApprovals,
                btnApprove,
                btnReject
            });
            
            // Add tabs to tab control
            tabControl.TabPages.Add(tabApprovals);
            tabControl.TabPages.Add(tabEvents);
            tabControl.TabPages.Add(tabCompanies);
            tabControl.TabPages.Add(tabReports);
            
            // Logout button
            btnLogout = new Button
            {
                Text = "Logout",
                Location = new System.Drawing.Point(770, 20),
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
            
            // Add placeholder message on other tabs
            AddPlaceholderMessage(tabEvents, "Job fair event management will be available here.");
            AddPlaceholderMessage(tabCompanies, "Company management will be available here.");
            AddPlaceholderMessage(tabReports, "System reports will be available here.");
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
        
        private void LoadPendingApprovals()
        {
            try
            {
                // Get pending approvals
                DataTable pendingApprovals = DatabaseHelper.ExecuteStoredProcedure("sp_GetPendingApprovals");
                
                dgvPendingApprovals.DataSource = pendingApprovals;
                
                // Hide UserID column but keep it for reference
                if (dgvPendingApprovals.Columns.Contains("UserID"))
                {
                    dgvPendingApprovals.Columns["UserID"].Visible = false;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error loading pending approvals: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void BtnApprove_Click(object sender, EventArgs e)
        {
            if (dgvPendingApprovals.SelectedRows.Count == 0)
            {
                MessageBox.Show("Please select a user to approve.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            
            try
            {
                int userID = Convert.ToInt32(dgvPendingApprovals.SelectedRows[0].Cells["UserID"].Value);
                string userName = dgvPendingApprovals.SelectedRows[0].Cells["FirstName"].Value.ToString() + " " + 
                                  dgvPendingApprovals.SelectedRows[0].Cells["LastName"].Value.ToString();
                
                DialogResult result = MessageBox.Show($"Are you sure you want to approve {userName}?", 
                                                     "Confirm Approval", 
                                                     MessageBoxButtons.YesNo, 
                                                     MessageBoxIcon.Question);
                
                if (result == DialogResult.Yes)
                {
                    var parameters = DatabaseHelper.CreateParameters(
                        ("@UserID", userID),
                        ("@IsApproved", true),
                        ("@AdminID", GlobalConfig.CurrentUser.UserID)
                    );
                    
                    DataTable response = DatabaseHelper.ExecuteStoredProcedure("sp_ApproveRejectUser", parameters);
                    
                    if (response.Rows.Count > 0 && response.Columns.Contains("Message"))
                    {
                        MessageBox.Show(response.Rows[0]["Message"].ToString(), "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);
                        LoadPendingApprovals(); // Reload the grid
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error approving user: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void BtnReject_Click(object sender, EventArgs e)
        {
            if (dgvPendingApprovals.SelectedRows.Count == 0)
            {
                MessageBox.Show("Please select a user to reject.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            
            try
            {
                int userID = Convert.ToInt32(dgvPendingApprovals.SelectedRows[0].Cells["UserID"].Value);
                string userName = dgvPendingApprovals.SelectedRows[0].Cells["FirstName"].Value.ToString() + " " + 
                                  dgvPendingApprovals.SelectedRows[0].Cells["LastName"].Value.ToString();
                
                DialogResult result = MessageBox.Show($"Are you sure you want to reject {userName}?", 
                                                     "Confirm Rejection", 
                                                     MessageBoxButtons.YesNo, 
                                                     MessageBoxIcon.Question);
                
                if (result == DialogResult.Yes)
                {
                    var parameters = DatabaseHelper.CreateParameters(
                        ("@UserID", userID),
                        ("@IsApproved", false),
                        ("@AdminID", GlobalConfig.CurrentUser.UserID)
                    );
                    
                    DataTable response = DatabaseHelper.ExecuteStoredProcedure("sp_ApproveRejectUser", parameters);
                    
                    if (response.Rows.Count > 0 && response.Columns.Contains("Message"))
                    {
                        MessageBox.Show(response.Rows[0]["Message"].ToString(), "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);
                        LoadPendingApprovals(); // Reload the grid
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error rejecting user: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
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