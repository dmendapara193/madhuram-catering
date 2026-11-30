using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace MadhuramCatering.Admin
{
    public partial class Customers : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCustomers(null);
            }
        }

        private void LoadCustomers(string searchText)
        {
            lblDatabaseError.Text = "";
            const string summarySql = @"WITH CustomerRoster AS
                (
                    SELECT CustomerName, Email, Phone, CreatedAt AS RegisteredAt FROM dbo.CustomerAccounts
                    UNION ALL
                    SELECT CustomerName, CustomerEmail, CustomerPhone, CreatedAt
                    FROM
                    (
                        SELECT b.CustomerName, b.CustomerEmail, b.CustomerPhone, b.CreatedAt,
                            ROW_NUMBER() OVER (PARTITION BY b.CustomerEmail ORDER BY b.CreatedAt, b.BookingID) AS RowNumber
                        FROM dbo.Bookings b
                        WHERE NOT EXISTS (SELECT 1 FROM dbo.CustomerAccounts a WHERE a.Email=b.CustomerEmail)
                    ) legacy WHERE RowNumber=1
                ), BookingActivity AS
                (
                    SELECT CustomerEmail,
                        MAX(CASE WHEN Status<>N'Cancelled' THEN 1 ELSE 0 END) AS HasActiveBooking
                    FROM dbo.Bookings
                    GROUP BY CustomerEmail
                )
                SELECT COUNT(*) AS TotalCustomers,
                    COALESCE(SUM(COALESCE(ba.HasActiveBooking, 0)), 0) AS ActiveCustomers,
                    COALESCE(SUM(CASE WHEN RegisteredAt >= DATEADD(day, -30, SYSUTCDATETIME()) THEN 1 ELSE 0 END), 0) AS NewCustomers
                FROM CustomerRoster c
                LEFT JOIN BookingActivity ba ON ba.CustomerEmail=c.Email;";
            const string customersSql = @"WITH CustomerRoster AS
                (
                    SELECT CustomerName, Email, Phone, CreatedAt AS RegisteredAt FROM dbo.CustomerAccounts
                    UNION ALL
                    SELECT CustomerName, CustomerEmail, CustomerPhone, CreatedAt
                    FROM
                    (
                        SELECT b.CustomerName, b.CustomerEmail, b.CustomerPhone, b.CreatedAt,
                            ROW_NUMBER() OVER (PARTITION BY b.CustomerEmail ORDER BY b.CreatedAt, b.BookingID) AS RowNumber
                        FROM dbo.Bookings b
                        WHERE NOT EXISTS (SELECT 1 FROM dbo.CustomerAccounts a WHERE a.Email=b.CustomerEmail)
                    ) legacy WHERE RowNumber=1
                ), BookingSummary AS
                (
                    SELECT CustomerEmail, COUNT(*) AS BookingCount, MAX(CreatedAt) AS LatestBookingDate
                    FROM dbo.Bookings GROUP BY CustomerEmail
                ), LatestBooking AS
                (
                    SELECT CustomerEmail, Status,
                        ROW_NUMBER() OVER (PARTITION BY CustomerEmail ORDER BY CreatedAt DESC, BookingID DESC) AS RowNumber
                    FROM dbo.Bookings
                )
                SELECT COALESCE(bs.BookingCount, 0) AS BookingCount, c.CustomerName, c.Email, c.Phone,
                    c.RegisteredAt AS RegistrationDate, bs.LatestBookingDate, COALESCE(lb.Status, N'No bookings') AS Status
                FROM CustomerRoster c
                LEFT JOIN BookingSummary bs ON bs.CustomerEmail=c.Email
                LEFT JOIN LatestBooking lb ON lb.CustomerEmail=c.Email AND lb.RowNumber=1
                WHERE @Search IS NULL OR c.CustomerName LIKE @Search OR c.Email LIKE @Search OR c.Phone LIKE @Search
                ORDER BY c.CustomerName, c.Email;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                {
                    connection.Open();
                    using (SqlCommand summary = new SqlCommand(summarySql, connection))
                    using (SqlDataReader reader = summary.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblTotalCustomers.Text = Convert.ToInt32(reader["TotalCustomers"]).ToString("N0");
                            lblActiveCustomers.Text = Convert.ToInt32(reader["ActiveCustomers"]).ToString("N0");
                            lblNewCustomers.Text = Convert.ToInt32(reader["NewCustomers"]).ToString("N0");
                        }
                    }

                    using (SqlCommand customers = new SqlCommand(customersSql, connection))
                    {
                        SqlParameter search = customers.Parameters.Add("@Search", SqlDbType.NVarChar, 500);
                        search.Value = string.IsNullOrWhiteSpace(searchText) ? (object)DBNull.Value : "%" + searchText.Trim() + "%";
                        DataTable results = new DataTable();
                        using (SqlDataAdapter adapter = new SqlDataAdapter(customers))
                        {
                            adapter.Fill(results);
                        }
                        gvCustomers.DataSource = results;
                        gvCustomers.DataBind();
                    }
                }
            }
            catch (SqlException ex)
            {
                ShowDatabaseUnavailable();
                lblDatabaseError.Text = "Customer data is unavailable (SQL error " + ex.Number + "). Check that the current CateringDatabase.sql script has been applied.";
            }
            catch (InvalidOperationException)
            {
                ShowDatabaseUnavailable();
            }
        }

        private void ShowDatabaseUnavailable()
        {
            lblTotalCustomers.Text = "—";
            lblActiveCustomers.Text = "—";
            lblNewCustomers.Text = "—";
            gvCustomers.DataSource = null;
            gvCustomers.DataBind();
            lblDatabaseError.Text = "Customer data is unavailable. Check that LocalDB is running and the Catering database has been created.";
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadCustomers(txtSearch.Text);
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            LoadCustomers(null);
        }

        protected void gvCustomers_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ViewCustomerBookings") return;
            string email = Convert.ToString(e.CommandArgument);
            if (string.IsNullOrWhiteSpace(email) || email.Length > 254) return;

            const string sql = @"SELECT BookingID, CreatedAt, EventType, EventDate, PackageName,
                    CustomMenuItems, PackageItemsSnapshot, Guests, Amount, Status
                FROM dbo.Bookings WHERE CustomerEmail=@Email
                ORDER BY CreatedAt DESC, BookingID DESC;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    command.Parameters.Add("@Email", SqlDbType.NVarChar, 254).Value = email;
                    DataTable bookings = new DataTable();
                    adapter.Fill(bookings);
                    gvCustomerBookings.DataSource = bookings;
                    gvCustomerBookings.DataBind();
                    pnlCustomerBookings.Visible = true;
                    lblSelectedCustomer.Text = Server.HtmlEncode(GetCustomerName(email));
                    lblSelectedCustomerEmail.Text = Server.HtmlEncode(email);
                }
            }
            catch (SqlException)
            {
                lblDatabaseError.Text = "Could not load bookings for this customer.";
            }
        }

        private string GetCustomerName(string email)
        {
            const string sql = @"SELECT COALESCE(
                    (SELECT CustomerName FROM dbo.CustomerAccounts WHERE Email=@Email),
                    (SELECT TOP (1) CustomerName FROM dbo.Bookings WHERE CustomerEmail=@Email ORDER BY CreatedAt DESC, BookingID DESC));";
            using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.Add("@Email", SqlDbType.NVarChar, 254).Value = email;
                connection.Open();
                object name = command.ExecuteScalar();
                return name == null || name == DBNull.Value ? email : Convert.ToString(name);
            }
        }

        protected void btnCloseCustomerBookings_Click(object sender, EventArgs e)
        {
            pnlCustomerBookings.Visible = false;
        }
    }
}
