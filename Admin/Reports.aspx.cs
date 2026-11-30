using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;

namespace MadhuramCatering.Admin
{
    public partial class Reports : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadReports(null, null, "All");
            }
        }

        private void LoadReports(DateTime? fromDate, DateTime? toDate, string status)
        {
            lblReportMessage.Text = "";
            const string summarySql = @"WITH PaymentByBooking AS
                (
                    SELECT BookingID,
                        SUM(CASE WHEN Status=N'Completed' THEN Amount ELSE 0 END) AS PaidAmount,
                        SUM(CASE WHEN Status=N'Pending' THEN Amount ELSE 0 END) AS UnpaidAmount,
                        SUM(CASE WHEN Status=N'Refunded' THEN Amount ELSE 0 END) AS RefundedAmount
                    FROM dbo.Payments GROUP BY BookingID
                )
                SELECT COUNT(*) AS TotalBookings,
                    COALESCE(SUM(CASE WHEN b.Status=N'Confirmed' THEN 1 ELSE 0 END),0) AS ConfirmedBookings,
                    COALESCE(SUM(CASE WHEN b.Status=N'Pending' THEN 1 ELSE 0 END),0) AS PendingBookings,
                    COALESCE(SUM(CASE WHEN b.Status=N'Confirmed' THEN 1 ELSE 0 END),0) AS StatusConfirmed,
                    COALESCE(SUM(CASE WHEN b.Status=N'Pending' THEN 1 ELSE 0 END),0) AS StatusPending,
                    COALESCE(SUM(CASE WHEN b.Status=N'Completed' THEN 1 ELSE 0 END),0) AS StatusCompleted,
                    COALESCE(SUM(CASE WHEN b.Status=N'Cancelled' THEN 1 ELSE 0 END),0) AS StatusCancelled,
                    COALESCE(SUM(CASE WHEN b.Status<>N'Cancelled' THEN b.Amount ELSE 0 END),0) AS BookingValue,
                    COALESCE(SUM(p.PaidAmount),0) AS PaidAmount,
                    COALESCE(SUM(p.UnpaidAmount),0) AS UnpaidAmount,
                    COALESCE(SUM(p.RefundedAmount),0) AS RefundedAmount
                FROM dbo.Bookings b
                LEFT JOIN PaymentByBooking p ON p.BookingID=b.BookingID
                WHERE (@FromDate IS NULL OR b.EventDate>=@FromDate)
                  AND (@ToDate IS NULL OR b.EventDate<=@ToDate)
                  AND (@Status=N'All' OR b.Status=@Status);";
            const string detailsSql = @"SELECT BookingID, CustomerName, EventType, EventDate, Guests,
                Amount, Status AS BookingStatus, PackageName
                FROM dbo.Bookings
                WHERE (@FromDate IS NULL OR EventDate>=@FromDate)
                  AND (@ToDate IS NULL OR EventDate<=@ToDate)
                  AND (@Status=N'All' OR Status=@Status)
                ORDER BY EventDate DESC, BookingID DESC;";

            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                {
                    connection.Open();
                    using (SqlCommand summary = new SqlCommand(summarySql, connection))
                    {
                        AddFilters(summary, fromDate, toDate, status);
                        using (SqlDataReader reader = summary.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                lblTotalBookings.Text = Convert.ToInt32(reader["TotalBookings"]).ToString("N0");
                                lblConfirmedBookings.Text = Convert.ToInt32(reader["ConfirmedBookings"]).ToString("N0");
                                lblPendingBookings.Text = Convert.ToInt32(reader["PendingBookings"]).ToString("N0");
                                lblStatusConfirmed.Text = Convert.ToInt32(reader["StatusConfirmed"]).ToString("N0");
                                lblStatusPending.Text = Convert.ToInt32(reader["StatusPending"]).ToString("N0");
                                lblStatusCompleted.Text = Convert.ToInt32(reader["StatusCompleted"]).ToString("N0");
                                lblStatusCancelled.Text = Convert.ToInt32(reader["StatusCancelled"]).ToString("N0");
                                lblTotalRevenue.Text = "\u20B9" + Convert.ToDecimal(reader["BookingValue"]).ToString("N2", CultureInfo.InvariantCulture);
                                lblPaidAmount.Text = "\u20B9" + Convert.ToDecimal(reader["PaidAmount"]).ToString("N2", CultureInfo.InvariantCulture);
                                lblUnpaidAmount.Text = "\u20B9" + Convert.ToDecimal(reader["UnpaidAmount"]).ToString("N2", CultureInfo.InvariantCulture);
                                lblRefundedAmount.Text = "\u20B9" + Convert.ToDecimal(reader["RefundedAmount"]).ToString("N2", CultureInfo.InvariantCulture);
                            }
                        }
                    }

                    using (SqlCommand details = new SqlCommand(detailsSql, connection))
                    {
                        AddFilters(details, fromDate, toDate, status);
                        DataTable rows = new DataTable();
                        using (SqlDataAdapter adapter = new SqlDataAdapter(details))
                        {
                            adapter.Fill(rows);
                        }
                        gvReports.DataSource = rows;
                        gvReports.DataBind();
                    }
                }
            }
            catch (SqlException)
            {
                ShowUnavailable();
            }
            catch (InvalidOperationException)
            {
                ShowUnavailable();
            }
        }

        private static void AddFilters(SqlCommand command, DateTime? fromDate, DateTime? toDate, string status)
        {
            command.Parameters.Add("@FromDate", SqlDbType.Date).Value = fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value;
            command.Parameters.Add("@ToDate", SqlDbType.Date).Value = toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value;
            command.Parameters.Add("@Status", SqlDbType.NVarChar, 20).Value = status;
        }

        private void ShowUnavailable()
        {
            lblTotalBookings.Text = "\u2014";
            lblConfirmedBookings.Text = "\u2014";
            lblPendingBookings.Text = "\u2014";
            lblTotalRevenue.Text = "Unavailable";
            lblPaidAmount.Text = "Unavailable";
            lblUnpaidAmount.Text = "Unavailable";
            lblRefundedAmount.Text = "Unavailable";
            lblStatusConfirmed.Text = "\u2014";
            lblStatusPending.Text = "\u2014";
            lblStatusCompleted.Text = "\u2014";
            lblStatusCancelled.Text = "\u2014";
            gvReports.DataSource = null;
            gvReports.DataBind();
            lblReportMessage.Text = "Report data is unavailable. Check that LocalDB is running and the Catering database exists.";
        }

        protected void btnGenerate_Click(object sender, EventArgs e)
        {
            DateTime fromDate = DateTime.MinValue;
            DateTime toDate = DateTime.MinValue;
            bool hasFromDate = !string.IsNullOrWhiteSpace(txtFromDate.Text);
            bool hasToDate = !string.IsNullOrWhiteSpace(txtToDate.Text);
            if (hasFromDate != hasToDate)
            {
                lblReportMessage.Text = "Select both dates, or leave both blank to include all dates.";
                return;
            }
            if (hasFromDate && (!DateTime.TryParseExact(txtFromDate.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out fromDate) ||
                !DateTime.TryParseExact(txtToDate.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out toDate)))
            {
                lblReportMessage.Text = "Please enter valid dates.";
                return;
            }
            if (hasFromDate && fromDate > toDate)
            {
                lblReportMessage.Text = "From Date cannot be later than To Date.";
                return;
            }

            LoadReports(hasFromDate ? (DateTime?)fromDate : null, hasToDate ? (DateTime?)toDate : null, ddlReportType.SelectedValue);
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            txtFromDate.Text = "";
            txtToDate.Text = "";
            ddlReportType.SelectedValue = "All";
            LoadReports(null, null, "All");
        }
    }
}
