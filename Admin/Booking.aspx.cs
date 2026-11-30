using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MadhuramCatering.Admin
{
    public partial class Booking : Page
    {
        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadBookings(null);
            }
        }

        private void LoadBookings(string searchText)
        {
            lblDatabaseError.Text = "";
            const string summarySql = @"SELECT COUNT(*) AS TotalBookings,
                COALESCE(SUM(CASE WHEN Status = N'Pending' THEN 1 ELSE 0 END), 0) AS PendingBookings,
                COALESCE(SUM(CASE WHEN Status = N'Confirmed' THEN 1 ELSE 0 END), 0) AS ConfirmedBookings,
                COALESCE(SUM(CASE WHEN Status = N'Completed' THEN 1 ELSE 0 END), 0) AS CompletedBookings
                FROM dbo.Bookings;";
            const string bookingsSql = @"SELECT BookingID, CustomerName, EventType, EventDate,
                Guests, Amount, Status, PackageName, CustomMenuItems, PackageItemsSnapshot FROM dbo.Bookings
                WHERE @Search IS NULL OR CustomerName LIKE @Search OR
                    CONVERT(NVARCHAR(20), BookingID) LIKE @Search
                ORDER BY CreatedAt DESC, BookingID DESC;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    using (SqlCommand summary = new SqlCommand(summarySql, connection))
                    using (SqlDataReader reader = summary.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblTotalBookings.Text = reader["TotalBookings"].ToString();
                            lblPendingBookings.Text = reader["PendingBookings"].ToString();
                            lblConfirmedBookings.Text = reader["ConfirmedBookings"].ToString();
                            lblCompletedBookings.Text = reader["CompletedBookings"].ToString();
                        }
                    }

                    using (SqlCommand bookings = new SqlCommand(bookingsSql, connection))
                    {
                        SqlParameter search = bookings.Parameters.Add("@Search", SqlDbType.NVarChar, 170);
                        search.Value = string.IsNullOrWhiteSpace(searchText) ? (object)DBNull.Value : "%" + searchText.Trim() + "%";
                        DataTable results = new DataTable();
                        using (SqlDataAdapter adapter = new SqlDataAdapter(bookings))
                        {
                            adapter.Fill(results);
                        }
                        gvBookings.DataSource = results;
                        gvBookings.DataBind();
                    }
                }
            }
            catch (SqlException)
            {
                ResetSummary();
                gvBookings.DataSource = null;
                gvBookings.DataBind();
                lblDatabaseError.Text = "Bookings are unavailable. Check that LocalDB is running and the Catering database script has been applied.";
            }
            catch (InvalidOperationException)
            {
                ResetSummary();
                gvBookings.DataSource = null;
                gvBookings.DataBind();
                lblDatabaseError.Text = "Booking storage is not configured. Please contact the site administrator.";
            }
        }

        private void ResetSummary()
        {
            lblTotalBookings.Text = "0";
            lblPendingBookings.Text = "0";
            lblConfirmedBookings.Text = "0";
            lblCompletedBookings.Text = "0";
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadBookings(txtSearch.Text);
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            LoadBookings(null);
        }

        protected void gvBookings_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteBooking")
            {
                UpdateBooking(e.CommandArgument, null);
            }
            else if (e.CommandName == "UpdateBookingStatus")
            {
                Control source = e.CommandSource as Control;
                GridViewRow row = source == null ? null : source.NamingContainer as GridViewRow;
                DropDownList status = row == null ? null : row.FindControl("ddlStatus") as DropDownList;
                if (status != null && (status.SelectedValue == "Pending" || status.SelectedValue == "Confirmed" ||
                    status.SelectedValue == "Completed" || status.SelectedValue == "Cancelled"))
                {
                    UpdateBooking(e.CommandArgument, status.SelectedValue);
                }
            }
        }

        private void UpdateBooking(object bookingIdValue, string status)
        {
            int bookingId;
            if (!int.TryParse(Convert.ToString(bookingIdValue), out bookingId))
            {
                lblDatabaseError.Text = "Invalid booking ID.";
                return;
            }

            string sql = status == null
                ? "DELETE FROM dbo.Bookings WHERE BookingID = @BookingID;"
                : "UPDATE dbo.Bookings SET Status = @Status WHERE BookingID = @BookingID;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@BookingID", SqlDbType.Int).Value = bookingId;
                    if (status != null)
                    {
                        command.Parameters.Add("@Status", SqlDbType.NVarChar, 20).Value = status;
                    }
                    connection.Open();
                    if (command.ExecuteNonQuery() == 0)
                    {
                        lblDatabaseError.Text = "That booking no longer exists.";
                    }
                }
            }
            catch (SqlException ex)
            {
                lblDatabaseError.Text = status == null && ex.Number == 547
                    ? "This booking has payment records and cannot be deleted. Mark it Cancelled instead."
                    : "The booking could not be updated. Check that LocalDB is running.";
            }
            catch (InvalidOperationException)
            {
                lblDatabaseError.Text = "Booking storage is not configured. Please contact the site administrator.";
            }

            LoadBookings(txtSearch.Text);
        }
    }
}
