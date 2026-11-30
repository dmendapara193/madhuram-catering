using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MadhuramCatering.Admin
{
    public partial class Payments : Page
    {
        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadPayments(null, "All");
            }
        }

        private void LoadPayments(string searchText, string status)
        {
            lblPaymentMessage.Text = "";
            const string summarySql = @"SELECT
                COALESCE(SUM(CASE WHEN Status=N'Completed' THEN Amount ELSE 0 END),0) AS CompletedAmount,
                COALESCE(SUM(CASE WHEN Status=N'Completed' THEN 1 ELSE 0 END),0) AS CompletedCount,
                COALESCE(SUM(CASE WHEN Status=N'Pending' THEN 1 ELSE 0 END),0) AS PendingCount,
                COALESCE(SUM(CASE WHEN Status=N'Refunded' THEN Amount ELSE 0 END),0) AS RefundedAmount
                FROM dbo.Payments;";
            const string rowsSql = @"SELECT p.PaymentID, b.CustomerName, p.BookingID, p.PaymentDate,
                p.Amount, p.PaymentMethod, p.Status
                FROM dbo.Payments p INNER JOIN dbo.Bookings b ON b.BookingID=p.BookingID
                WHERE (@Status=N'All' OR p.Status=@Status)
                  AND (@Search IS NULL OR b.CustomerName LIKE @Search OR CONVERT(NVARCHAR(20),p.PaymentID) LIKE @Search OR CONVERT(NVARCHAR(20),p.BookingID) LIKE @Search)
                ORDER BY p.PaymentDate DESC, p.PaymentID DESC;";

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
                            lblTotalRevenue.Text = "₹" + Convert.ToDecimal(reader["CompletedAmount"]).ToString("N2", CultureInfo.InvariantCulture);
                            lblCompletedPayments.Text = Convert.ToInt32(reader["CompletedCount"]).ToString("N0");
                            lblPendingPayments.Text = Convert.ToInt32(reader["PendingCount"]).ToString("N0");
                            lblRefundedPayments.Text = "₹" + Convert.ToDecimal(reader["RefundedAmount"]).ToString("N2", CultureInfo.InvariantCulture);
                        }
                    }

                    using (SqlCommand rows = new SqlCommand(rowsSql, connection))
                    {
                        rows.Parameters.Add("@Status", SqlDbType.NVarChar, 20).Value = status;
                        rows.Parameters.Add("@Search", SqlDbType.NVarChar, 500).Value = string.IsNullOrWhiteSpace(searchText) ? (object)DBNull.Value : "%" + searchText.Trim() + "%";
                        DataTable payments = new DataTable();
                        using (SqlDataAdapter adapter = new SqlDataAdapter(rows))
                        {
                            adapter.Fill(payments);
                        }
                        gvPayments.DataSource = payments;
                        gvPayments.DataBind();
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

        private void ShowUnavailable()
        {
            lblTotalRevenue.Text = "Unavailable";
            lblCompletedPayments.Text = "—";
            lblPendingPayments.Text = "—";
            lblRefundedPayments.Text = "—";
            gvPayments.DataSource = null;
            gvPayments.DataBind();
            lblPaymentMessage.Text = "Payment data is unavailable. Apply the updated CateringDatabase.sql script and check that LocalDB is running.";
        }

        protected void btnRecordPayment_Click(object sender, EventArgs e)
        {
            int bookingId;
            decimal amount;
            if (!int.TryParse(txtBookingId.Text.Trim(), out bookingId) || bookingId <= 0 ||
                !decimal.TryParse(txtAmount.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out amount) || amount <= 0)
            {
                lblPaymentMessage.Text = "Enter a valid booking ID and positive payment amount.";
                return;
            }

            try
            {
                using (SqlConnection connection = new SqlConnection(ConnectionString))
                {
                    connection.Open();
                    using (SqlTransaction transaction = connection.BeginTransaction(IsolationLevel.Serializable))
                    {
                        decimal bookingAmount;
                        using (SqlCommand booking = new SqlCommand("SELECT Amount FROM dbo.Bookings WITH (UPDLOCK, HOLDLOCK) WHERE BookingID=@BookingID;", connection, transaction))
                        {
                            booking.Parameters.Add("@BookingID", SqlDbType.Int).Value = bookingId;
                            object result = booking.ExecuteScalar();
                            if (result == null || result == DBNull.Value)
                            {
                                transaction.Rollback();
                                lblPaymentMessage.Text = "That booking ID does not exist.";
                                return;
                            }
                            bookingAmount = Convert.ToDecimal(result);
                        }

                        decimal amountAlreadyApplied;
                        using (SqlCommand sum = new SqlCommand(@"SELECT COALESCE(SUM(CASE WHEN Status=N'Completed' THEN Amount WHEN Status=N'Refunded' THEN -Amount ELSE 0 END),0)
                            FROM dbo.Payments WHERE BookingID=@BookingID;", connection, transaction))
                        {
                            sum.Parameters.Add("@BookingID", SqlDbType.Int).Value = bookingId;
                            amountAlreadyApplied = Convert.ToDecimal(sum.ExecuteScalar());
                        }

                        string newStatus = ddlNewPaymentStatus.SelectedValue;
                        if ((newStatus == "Completed" && amount > bookingAmount - amountAlreadyApplied) ||
                            (newStatus == "Refunded" && amount > amountAlreadyApplied))
                        {
                            transaction.Rollback();
                            lblPaymentMessage.Text = "The amount exceeds the remaining booking balance or refundable payments.";
                            return;
                        }

                        const string insertSql = @"INSERT INTO dbo.Payments (BookingID, Amount, PaymentMethod, Status)
                            VALUES (@BookingID, @Amount, @PaymentMethod, @Status);";
                        using (SqlCommand insert = new SqlCommand(insertSql, connection, transaction))
                        {
                            insert.Parameters.Add("@BookingID", SqlDbType.Int).Value = bookingId;
                            SqlParameter paymentAmount = insert.Parameters.Add("@Amount", SqlDbType.Decimal);
                            paymentAmount.Precision = 12;
                            paymentAmount.Scale = 2;
                            paymentAmount.Value = amount;
                            insert.Parameters.Add("@PaymentMethod", SqlDbType.NVarChar, 30).Value = ddlMethod.SelectedValue;
                            insert.Parameters.Add("@Status", SqlDbType.NVarChar, 20).Value = newStatus;
                            insert.ExecuteNonQuery();
                        }
                        transaction.Commit();
                    }
                }

                txtBookingId.Text = "";
                txtAmount.Text = "";
                lblPaymentMessage.Text = "Payment record saved.";
            }
            catch (SqlException)
            {
                lblPaymentMessage.Text = "The payment could not be saved. Check the database setup and try again.";
            }
            catch (InvalidOperationException)
            {
                lblPaymentMessage.Text = "Payment storage is not configured.";
            }

            LoadPayments(txtSearch.Text, ddlPaymentStatus.SelectedValue);
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            LoadPayments(txtSearch.Text, ddlPaymentStatus.SelectedValue);
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlPaymentStatus.SelectedValue = "All";
            LoadPayments(null, "All");
        }

        protected void gvPayments_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewPayment")
            {
                lblPaymentMessage.Text = "Payment record " + Server.HtmlEncode(Convert.ToString(e.CommandArgument)) + " is shown in the table.";
            }
        }
    }
}
