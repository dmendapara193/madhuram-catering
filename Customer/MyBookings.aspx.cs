using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class MyBookings : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["CustomerUserID"] == null || string.IsNullOrWhiteSpace(Convert.ToString(Session["CustomerEmail"])))
            {
                Response.Redirect("CustomerLogin.aspx?required=1");
                return;
            }

            if (!IsPostBack)
                LoadBookings();
        }

        private void LoadBookings()
        {
            const string sql = @"SELECT BookingID, CreatedAt, EventType, EventDate, PackageName,
                    CustomMenuItems, PackageItemsSnapshot, Guests, Amount, Status
                FROM dbo.Bookings
                WHERE CustomerEmail=@Email
                ORDER BY CreatedAt DESC, BookingID DESC;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    command.Parameters.Add("@Email", SqlDbType.NVarChar, 254).Value = Convert.ToString(Session["CustomerEmail"]);
                    DataTable bookings = new DataTable();
                    adapter.Fill(bookings);
                    gvMyBookings.DataSource = bookings;
                    gvMyBookings.DataBind();
                    gvMyBookings.Visible = bookings.Rows.Count > 0;
                    pnlNoBookings.Visible = bookings.Rows.Count == 0;
                }
            }
            catch (SqlException)
            {
                lblBookingsMessage.Text = "Your bookings are temporarily unavailable. Please try again later.";
            }
            catch (InvalidOperationException)
            {
                lblBookingsMessage.Text = "The booking database connection is unavailable.";
            }
        }
    }
}
