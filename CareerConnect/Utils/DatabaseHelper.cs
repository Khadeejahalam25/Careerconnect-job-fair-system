using System;
using System.Data;
using System.Data.SqlClient;

namespace CareerConnect.Utils
{
    public static class DatabaseHelper
    {
        public static User AuthenticateUser(string email, string password)
        {
            User user = null;

            using (SqlConnection connection = new SqlConnection(GlobalConfig.CnnString))
            {
                SqlCommand cmd = new SqlCommand("sp_AuthenticateUser", connection);
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("@Email", email);
                cmd.Parameters.AddWithValue("@Password", password);

                connection.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    user = new User
                    {
                        UserID = Convert.ToInt32(reader["UserID"]),
                        Email = reader["Email"].ToString(),
                        FirstName = reader["FirstName"].ToString(),
                        LastName = reader["LastName"].ToString(),
                        UserRole = reader["UserRole"].ToString(),
                        IsApproved = Convert.ToBoolean(reader["IsApproved"]),
                        RoleID = reader["RoleID"] != DBNull.Value ? Convert.ToInt32(reader["RoleID"]) : (int?)null
                    };
                }
                reader.Close();
            }

            return user;
        }

        public static DataTable ExecuteStoredProcedure(string storedProcedureName, SqlParameter[] parameters = null)
        {
            DataTable dataTable = new DataTable();

            using (SqlConnection connection = new SqlConnection(GlobalConfig.CnnString))
            {
                SqlCommand cmd = new SqlCommand(storedProcedureName, connection);
                cmd.CommandType = CommandType.StoredProcedure;

                if (parameters != null)
                {
                    cmd.Parameters.AddRange(parameters);
                }

                connection.Open();
                SqlDataAdapter dataAdapter = new SqlDataAdapter(cmd);
                dataAdapter.Fill(dataTable);
            }

            return dataTable;
        }

        public static int ExecuteNonQueryStoredProcedure(string storedProcedureName, SqlParameter[] parameters = null)
        {
            int result = 0;

            using (SqlConnection connection = new SqlConnection(GlobalConfig.CnnString))
            {
                SqlCommand cmd = new SqlCommand(storedProcedureName, connection);
                cmd.CommandType = CommandType.StoredProcedure;

                if (parameters != null)
                {
                    cmd.Parameters.AddRange(parameters);
                }

                connection.Open();
                result = cmd.ExecuteNonQuery();
            }

            return result;
        }

        public static object ExecuteScalarStoredProcedure(string storedProcedureName, SqlParameter[] parameters = null)
        {
            object result = null;

            using (SqlConnection connection = new SqlConnection(GlobalConfig.CnnString))
            {
                SqlCommand cmd = new SqlCommand(storedProcedureName, connection);
                cmd.CommandType = CommandType.StoredProcedure;

                if (parameters != null)
                {
                    cmd.Parameters.AddRange(parameters);
                }

                connection.Open();
                result = cmd.ExecuteScalar();
            }

            return result;
        }

        public static DataSet ExecuteDataSetStoredProcedure(string storedProcedureName, SqlParameter[] parameters = null)
        {
            DataSet dataSet = new DataSet();

            using (SqlConnection connection = new SqlConnection(GlobalConfig.CnnString))
            {
                SqlCommand cmd = new SqlCommand(storedProcedureName, connection);
                cmd.CommandType = CommandType.StoredProcedure;

                if (parameters != null)
                {
                    cmd.Parameters.AddRange(parameters);
                }

                connection.Open();
                SqlDataAdapter dataAdapter = new SqlDataAdapter(cmd);
                dataAdapter.Fill(dataSet);
            }

            return dataSet;
        }

        public static SqlParameter[] CreateParameters(params (string name, object value)[] parameters)
        {
            SqlParameter[] sqlParameters = new SqlParameter[parameters.Length];

            for (int i = 0; i < parameters.Length; i++)
            {
                sqlParameters[i] = new SqlParameter(parameters[i].name, parameters[i].value ?? DBNull.Value);
            }

            return sqlParameters;
        }
    }
} 