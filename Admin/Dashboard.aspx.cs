
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MadhuramCatering.Admin
{
    public partial class Dashboard : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDashboardData();
            }
        }

        private void LoadDashboardData()
        {
            lblTotalBookings.Text = "0";
            lblPendingBookings.Text = "0";
            lblTotalCustomers.Text = "0";
            lblTotalRevenue.Text = "₹0";

            const string sql = @"SELECT COUNT(*) AS TotalBookings,
                COALESCE(SUM(CASE WHEN Status = N'Pending' THEN 1 ELSE 0 END), 0) AS PendingBookings,
                (SELECT COUNT(*) FROM dbo.CustomerAccounts) +
                    (SELECT COUNT(*) FROM
                        (SELECT b.CustomerEmail FROM dbo.Bookings b
                         WHERE NOT EXISTS (SELECT 1 FROM dbo.CustomerAccounts a WHERE a.Email=b.CustomerEmail)
                         GROUP BY b.CustomerEmail) AS LegacyCustomers) AS TotalCustomers,
                COALESCE(SUM(CASE WHEN Status <> N'Cancelled' THEN Amount ELSE 0 END), 0) AS BookingValue
                FROM dbo.Bookings;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    connection.Open();
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblTotalBookings.Text = Convert.ToInt32(reader["TotalBookings"]).ToString("N0");
                            lblPendingBookings.Text = Convert.ToInt32(reader["PendingBookings"]).ToString("N0");
                            lblTotalCustomers.Text = Convert.ToInt32(reader["TotalCustomers"]).ToString("N0");
                            lblTotalRevenue.Text = "₹" + Convert.ToDecimal(reader["BookingValue"]).ToString("N2");
                        }
                    }
                }
            }
            catch (SqlException)
            {
                lblTotalRevenue.Text = "Unavailable";
                lblTotalBookings.Text = "—";
                lblPendingBookings.Text = "—";
                lblTotalCustomers.Text = "—";
            }
            catch (InvalidOperationException)
            {
                lblTotalRevenue.Text = "Unavailable";
                lblTotalBookings.Text = "—";
                lblPendingBookings.Text = "—";
                lblTotalCustomers.Text = "—";
            }

            LoadRecentBookings();
        }

        private void LoadRecentBookings()
        {
            const string sql = @"SELECT TOP (5) BookingID, CustomerName, EventType, EventDate,
                    PackageName, CustomMenuItems, PackageItemsSnapshot, Guests, Amount, Status
                FROM dbo.Bookings
                ORDER BY CreatedAt DESC, BookingID DESC;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlDataAdapter adapter = new SqlDataAdapter(sql, connection))
                {
                    DataTable bookings = new DataTable();
                    adapter.Fill(bookings);
                    gvRecentBookings.DataSource = bookings;
                    gvRecentBookings.DataBind();
                }
            }
            catch (SqlException)
            {
                gvRecentBookings.DataSource = null;
                gvRecentBookings.DataBind();
                lblRecentBookingsMessage.Text = "Recent bookings are unavailable. Check the database setup.";
            }
            catch (InvalidOperationException)
            {
                lblRecentBookingsMessage.Text = "The booking database connection is unavailable.";
            }
        }
    }
}
