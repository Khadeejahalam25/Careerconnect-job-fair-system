using CareerConnect.Utils;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;

namespace CareerConnect.Forms
{
    public partial class RegisterForm : Form
    {
        private TextBox txtEmail;
        private TextBox txtPassword;
        private TextBox txtConfirmPassword;
        private TextBox txtFirstName;
        private TextBox txtLastName;
        private TextBox txtPhoneNumber;
        private ComboBox cmbUserType;
        
        // Student specific fields
        private Panel pnlStudentFields;
        private TextBox txtFastID;
        private ComboBox cmbDegreeProgram;
        private TextBox txtCurrentSemester;
        private TextBox txtCGPA;
        private DateTimePicker dtpExpectedGraduation;
        private TextBox txtLinkedIn;
        private TextBox txtGitHub;
        
        // Recruiter specific fields
        private Panel pnlRecruiterFields;
        private TextBox txtPosition;
        private TextBox txtDepartment;
        private ComboBox cmbCompany;
        
        private Button btnRegister;
        private Button btnCancel;
        
        public RegisterForm()
        {
            InitializeComponent();
            LoadCompanies();
        }
        
        private void InitializeComponent()
        {
            // Form setup
            this.Text = "CareerConnect - Register";
            this.Width = 600;
            this.Height = 600;
            this.FormBorderStyle = FormBorderStyle.FixedSingle;
            this.MaximizeBox = false;
            this.StartPosition = FormStartPosition.CenterScreen;
            
            // Common fields
            Label lblTitle = new Label
            {
                Text = "Register New Account",
                Font = new System.Drawing.Font("Microsoft Sans Serif", 16F, System.Drawing.FontStyle.Bold),
                AutoSize = true,
                Location = new System.Drawing.Point(150, 20)
            };
            
            Label lblUserType = new Label
            {
                Text = "Register as:",
                Location = new System.Drawing.Point(30, 70),
                AutoSize = true
            };
            
            cmbUserType = new ComboBox
            {
                Location = new System.Drawing.Point(150, 70),
                Width = 200,
                DropDownStyle = ComboBoxStyle.DropDownList
            };
            cmbUserType.Items.AddRange(new object[] { "Student", "Recruiter" });
            cmbUserType.SelectedIndex = 0;
            cmbUserType.SelectedIndexChanged += CmbUserType_SelectedIndexChanged;
            
            Label lblEmail = new Label
            {
                Text = "Email:",
                Location = new System.Drawing.Point(30, 110),
                AutoSize = true
            };
            
            txtEmail = new TextBox
            {
                Location = new System.Drawing.Point(150, 110),
                Width = 400
            };
            
            Label lblPassword = new Label
            {
                Text = "Password:",
                Location = new System.Drawing.Point(30, 150),
                AutoSize = true
            };
            
            txtPassword = new TextBox
            {
                Location = new System.Drawing.Point(150, 150),
                Width = 400,
                PasswordChar = '*'
            };
            
            Label lblConfirmPassword = new Label
            {
                Text = "Confirm Password:",
                Location = new System.Drawing.Point(30, 190),
                AutoSize = true
            };
            
            txtConfirmPassword = new TextBox
            {
                Location = new System.Drawing.Point(150, 190),
                Width = 400,
                PasswordChar = '*'
            };
            
            Label lblFirstName = new Label
            {
                Text = "First Name:",
                Location = new System.Drawing.Point(30, 230),
                AutoSize = true
            };
            
            txtFirstName = new TextBox
            {
                Location = new System.Drawing.Point(150, 230),
                Width = 400
            };
            
            Label lblLastName = new Label
            {
                Text = "Last Name:",
                Location = new System.Drawing.Point(30, 270),
                AutoSize = true
            };
            
            txtLastName = new TextBox
            {
                Location = new System.Drawing.Point(150, 270),
                Width = 400
            };
            
            Label lblPhoneNumber = new Label
            {
                Text = "Phone Number:",
                Location = new System.Drawing.Point(30, 310),
                AutoSize = true
            };
            
            txtPhoneNumber = new TextBox
            {
                Location = new System.Drawing.Point(150, 310),
                Width = 400
            };
            
            // Create student panel
            pnlStudentFields = new Panel
            {
                Location = new System.Drawing.Point(30, 350),
                Width = 520,
                Height = 210,
                Visible = true
            };
            
            Label lblFastID = new Label
            {
                Text = "FAST ID:",
                Location = new System.Drawing.Point(0, 0),
                AutoSize = true
            };
            
            txtFastID = new TextBox
            {
                Location = new System.Drawing.Point(120, 0),
                Width = 400
            };
            
            Label lblDegreeProgram = new Label
            {
                Text = "Degree Program:",
                Location = new System.Drawing.Point(0, 30),
                AutoSize = true
            };
            
            cmbDegreeProgram = new ComboBox
            {
                Location = new System.Drawing.Point(120, 30),
                Width = 150,
                DropDownStyle = ComboBoxStyle.DropDownList
            };
            cmbDegreeProgram.Items.AddRange(new object[] { "CS", "SE", "AI", "DS" });
            cmbDegreeProgram.SelectedIndex = 0;
            
            Label lblCurrentSemester = new Label
            {
                Text = "Current Semester:",
                Location = new System.Drawing.Point(0, 60),
                AutoSize = true
            };
            
            txtCurrentSemester = new TextBox
            {
                Location = new System.Drawing.Point(120, 60),
                Width = 150
            };
            
            Label lblCGPA = new Label
            {
                Text = "CGPA:",
                Location = new System.Drawing.Point(0, 90),
                AutoSize = true
            };
            
            txtCGPA = new TextBox
            {
                Location = new System.Drawing.Point(120, 90),
                Width = 150
            };
            
            Label lblExpectedGraduation = new Label
            {
                Text = "Expected Graduation:",
                Location = new System.Drawing.Point(0, 120),
                AutoSize = true
            };
            
            dtpExpectedGraduation = new DateTimePicker
            {
                Location = new System.Drawing.Point(120, 120),
                Width = 200,
                Format = DateTimePickerFormat.Short
            };
            
            Label lblLinkedIn = new Label
            {
                Text = "LinkedIn:",
                Location = new System.Drawing.Point(0, 150),
                AutoSize = true
            };
            
            txtLinkedIn = new TextBox
            {
                Location = new System.Drawing.Point(120, 150),
                Width = 400
            };
            
            Label lblGitHub = new Label
            {
                Text = "GitHub:",
                Location = new System.Drawing.Point(0, 180),
                AutoSize = true
            };
            
            txtGitHub = new TextBox
            {
                Location = new System.Drawing.Point(120, 180),
                Width = 400
            };
            
            // Add controls to student panel
            pnlStudentFields.Controls.AddRange(new Control[] {
                lblFastID, txtFastID,
                lblDegreeProgram, cmbDegreeProgram,
                lblCurrentSemester, txtCurrentSemester,
                lblCGPA, txtCGPA,
                lblExpectedGraduation, dtpExpectedGraduation,
                lblLinkedIn, txtLinkedIn,
                lblGitHub, txtGitHub
            });
            
            // Create recruiter panel
            pnlRecruiterFields = new Panel
            {
                Location = new System.Drawing.Point(30, 350),
                Width = 520,
                Height = 90,
                Visible = false
            };
            
            Label lblPosition = new Label
            {
                Text = "Position:",
                Location = new System.Drawing.Point(0, 0),
                AutoSize = true
            };
            
            txtPosition = new TextBox
            {
                Location = new System.Drawing.Point(120, 0),
                Width = 400
            };
            
            Label lblDepartment = new Label
            {
                Text = "Department:",
                Location = new System.Drawing.Point(0, 30),
                AutoSize = true
            };
            
            txtDepartment = new TextBox
            {
                Location = new System.Drawing.Point(120, 30),
                Width = 400
            };
            
            Label lblCompany = new Label
            {
                Text = "Company:",
                Location = new System.Drawing.Point(0, 60),
                AutoSize = true
            };
            
            cmbCompany = new ComboBox
            {
                Location = new System.Drawing.Point(120, 60),
                Width = 300,
                DropDownStyle = ComboBoxStyle.DropDownList
            };
            
            // Add controls to recruiter panel
            pnlRecruiterFields.Controls.AddRange(new Control[] {
                lblPosition, txtPosition,
                lblDepartment, txtDepartment,
                lblCompany, cmbCompany
            });
            
            // Create buttons
            btnRegister = new Button
            {
                Text = "Register",
                Location = new System.Drawing.Point(150, 510),
                Width = 120,
                Height = 30
            };
            btnRegister.Click += BtnRegister_Click;
            
            btnCancel = new Button
            {
                Text = "Cancel",
                Location = new System.Drawing.Point(300, 510),
                Width = 120,
                Height = 30
            };
            btnCancel.Click += BtnCancel_Click;
            
            // Add all controls to form
            this.Controls.AddRange(new Control[] {
                lblTitle,
                lblUserType, cmbUserType,
                lblEmail, txtEmail,
                lblPassword, txtPassword,
                lblConfirmPassword, txtConfirmPassword,
                lblFirstName, txtFirstName,
                lblLastName, txtLastName,
                lblPhoneNumber, txtPhoneNumber,
                pnlStudentFields,
                pnlRecruiterFields,
                btnRegister, btnCancel
            });
        }
        
        private void LoadCompanies()
        {
            try
            {
                // Get companies from database
                DataTable companies = DatabaseHelper.ExecuteStoredProcedure("sp_GetCompanies");
                
                cmbCompany.DataSource = companies;
                cmbCompany.DisplayMember = "CompanyName";
                cmbCompany.ValueMember = "CompanyID";
            }
            catch (Exception ex)
            {
                MessageBox.Show("Error loading companies: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void CmbUserType_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Show/hide panels based on selected user type
            string selectedType = cmbUserType.SelectedItem.ToString();
            
            pnlStudentFields.Visible = (selectedType == "Student");
            pnlRecruiterFields.Visible = (selectedType == "Recruiter");
            
            // Adjust form height
            this.Height = (selectedType == "Student") ? 600 : 540;
        }
        
        private void BtnRegister_Click(object sender, EventArgs e)
        {
            if (!ValidateInput())
                return;
            
            try
            {
                string userType = cmbUserType.SelectedItem.ToString();
                
                if (userType == "Student")
                {
                    RegisterStudent();
                }
                else if (userType == "Recruiter")
                {
                    RegisterRecruiter();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Registration error: " + ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private bool ValidateInput()
        {
            // Validate common fields
            if (string.IsNullOrWhiteSpace(txtEmail.Text) ||
                string.IsNullOrWhiteSpace(txtPassword.Text) ||
                string.IsNullOrWhiteSpace(txtConfirmPassword.Text) ||
                string.IsNullOrWhiteSpace(txtFirstName.Text) ||
                string.IsNullOrWhiteSpace(txtLastName.Text))
            {
                MessageBox.Show("Please fill in all required fields.", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return false;
            }
            
            if (txtPassword.Text != txtConfirmPassword.Text)
            {
                MessageBox.Show("Passwords do not match.", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return false;
            }
            
            string userType = cmbUserType.SelectedItem.ToString();
            
            // Validate student-specific fields
            if (userType == "Student")
            {
                if (string.IsNullOrWhiteSpace(txtFastID.Text) ||
                    string.IsNullOrWhiteSpace(txtCurrentSemester.Text) ||
                    string.IsNullOrWhiteSpace(txtCGPA.Text))
                {
                    MessageBox.Show("Please fill in all student information fields.", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return false;
                }
                
                // Validate CGPA is a decimal between 1.00 and 4.00
                if (!decimal.TryParse(txtCGPA.Text, out decimal cgpa) || cgpa < 1.00m || cgpa > 4.00m)
                {
                    MessageBox.Show("CGPA must be a decimal value between 1.00 and 4.00.", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return false;
                }
                
                // Validate current semester is a positive integer
                if (!int.TryParse(txtCurrentSemester.Text, out int semester) || semester <= 0)
                {
                    MessageBox.Show("Current semester must be a positive number.", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return false;
                }
            }
            
            // Validate recruiter-specific fields
            else if (userType == "Recruiter")
            {
                if (string.IsNullOrWhiteSpace(txtPosition.Text) ||
                    cmbCompany.SelectedIndex == -1)
                {
                    MessageBox.Show("Please fill in all recruiter information fields.", "Validation Error", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return false;
                }
            }
            
            return true;
        }
        
        private void RegisterStudent()
        {
            // Create parameters for stored procedure
            SqlParameter[] parameters = DatabaseHelper.CreateParameters(
                ("@Email", txtEmail.Text),
                ("@Password", txtPassword.Text),
                ("@FirstName", txtFirstName.Text),
                ("@LastName", txtLastName.Text),
                ("@PhoneNumber", txtPhoneNumber.Text),
                ("@FastID", txtFastID.Text),
                ("@DegreeProgram", cmbDegreeProgram.SelectedItem.ToString()),
                ("@CurrentSemester", int.Parse(txtCurrentSemester.Text)),
                ("@CGPA", decimal.Parse(txtCGPA.Text)),
                ("@ExpectedGraduation", dtpExpectedGraduation.Value),
                ("@LinkedIn", string.IsNullOrWhiteSpace(txtLinkedIn.Text) ? null : txtLinkedIn.Text),
                ("@GitHub", string.IsNullOrWhiteSpace(txtGitHub.Text) ? null : txtGitHub.Text)
            );
            
            // Execute stored procedure
            DataTable result = DatabaseHelper.ExecuteStoredProcedure("sp_RegisterStudent", parameters);
            
            if (result.Rows.Count > 0)
            {
                if (result.Columns.Contains("ErrorMessage"))
                {
                    MessageBox.Show("Registration error: " + result.Rows[0]["ErrorMessage"], "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {
                    MessageBox.Show("Student registration successful. Please wait for admin approval.", "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    this.DialogResult = DialogResult.OK;
                    this.Close();
                }
            }
        }
        
        private void RegisterRecruiter()
        {
            // Get the selected company ID
            int companyID = Convert.ToInt32(cmbCompany.SelectedValue);
            
            // Create parameters for stored procedure
            SqlParameter[] parameters = DatabaseHelper.CreateParameters(
                ("@Email", txtEmail.Text),
                ("@Password", txtPassword.Text),
                ("@FirstName", txtFirstName.Text),
                ("@LastName", txtLastName.Text),
                ("@PhoneNumber", txtPhoneNumber.Text),
                ("@Position", txtPosition.Text),
                ("@Department", txtDepartment.Text),
                ("@CompanyID", companyID)
            );
            
            // Execute stored procedure
            DataTable result = DatabaseHelper.ExecuteStoredProcedure("sp_RegisterRecruiter", parameters);
            
            if (result.Rows.Count > 0)
            {
                if (result.Columns.Contains("ErrorMessage"))
                {
                    MessageBox.Show("Registration error: " + result.Rows[0]["ErrorMessage"], "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {
                    MessageBox.Show("Recruiter registration successful. Please wait for admin approval.", "Success", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    this.DialogResult = DialogResult.OK;
                    this.Close();
                }
            }
        }
        
        private void BtnCancel_Click(object sender, EventArgs e)
        {
            this.DialogResult = DialogResult.Cancel;
            this.Close();
        }
    }
} 