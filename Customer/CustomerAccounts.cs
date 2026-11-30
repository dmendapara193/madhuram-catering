using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;

namespace MadhuramCatering.Customer
{
    internal static class CustomerAccounts
    {
        private const int Iterations = 100000;

        internal static bool Register(string name, string email, string phone, string password)
        {
            byte[] salt = new byte[16];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(salt);
            }

            byte[] hash = HashPassword(password, salt);
            const string sql = @"INSERT INTO dbo.CustomerAccounts (CustomerName, Email, Phone, PasswordSalt, PasswordHash)
                VALUES (@Name, @Email, @Phone, @Salt, @Hash);";
            using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.Add("@Name", SqlDbType.NVarChar, 150).Value = name;
                command.Parameters.Add("@Email", SqlDbType.NVarChar, 254).Value = email;
                command.Parameters.Add("@Phone", SqlDbType.NVarChar, 30).Value = phone;
                command.Parameters.Add("@Salt", SqlDbType.VarBinary, 16).Value = salt;
                command.Parameters.Add("@Hash", SqlDbType.VarBinary, 32).Value = hash;
                connection.Open();
                command.ExecuteNonQuery();
            }
            return true;
        }

        internal static bool TryLogin(string email, string password, out int customerId, out string name, out string phone)
        {
            customerId = 0;
            name = null;
            phone = null;
            const string sql = @"SELECT CustomerID, CustomerName, Phone, PasswordSalt, PasswordHash
                FROM dbo.CustomerAccounts WHERE Email=@Email;";
            using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.Add("@Email", SqlDbType.NVarChar, 254).Value = email;
                connection.Open();
                using (SqlDataReader reader = command.ExecuteReader(CommandBehavior.SingleRow))
                {
                    if (!reader.Read()) return false;
                    byte[] salt = (byte[])reader["PasswordSalt"];
                    byte[] expected = (byte[])reader["PasswordHash"];
                    byte[] actual = HashPassword(password, salt);
                    if (!FixedTimeEquals(expected, actual)) return false;
                    customerId = Convert.ToInt32(reader["CustomerID"]);
                    name = Convert.ToString(reader["CustomerName"]);
                    phone = Convert.ToString(reader["Phone"]);
                    return true;
                }
            }
        }

        private static byte[] HashPassword(string password, byte[] salt)
        {
            using (Rfc2898DeriveBytes deriveBytes = new Rfc2898DeriveBytes(password, salt, Iterations))
            {
                return deriveBytes.GetBytes(32);
            }
        }

        private static bool FixedTimeEquals(byte[] left, byte[] right)
        {
            if (left == null || right == null || left.Length != right.Length) return false;
            int difference = 0;
            for (int i = 0; i < left.Length; i++) difference |= left[i] ^ right[i];
            return difference == 0;
        }
    }
}
