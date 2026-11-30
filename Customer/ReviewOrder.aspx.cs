using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class ReviewOrder : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["CustomerUserID"] == null)
            {
                Response.Redirect("CustomerLogin.aspx?required=1");
                return;
            }

            if (Session["BookingAmount"] == null || Session["EventDate"] == null || Session["PackageID"] == null)
            {
                Response.Redirect("Packages.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadEventDetails();
            }
        }

        private void LoadEventDetails()
        {
            lblEventType.Text = Server.HtmlEncode(Convert.ToString(Session["EventType"]));
            lblEventDate.Text = Server.HtmlEncode(Convert.ToString(Session["EventDate"]));
            lblEventTime.Text = Server.HtmlEncode(Convert.ToString(Session["EventTime"]));
            lblGuests.Text = Server.HtmlEncode(Convert.ToString(Session["Guests"]));
            lblAddress.Text = Server.HtmlEncode(Convert.ToString(Session["Address"]));
            lblSuggestions.Text = Server.HtmlEncode(Convert.ToString(Session["Suggestions"]));
            string packageName = Convert.ToString(Session["PackageName"]);
            decimal packagePrice = Convert.ToDecimal(Session["PackagePrice"]);
            decimal total = Convert.ToDecimal(Session["BookingAmount"]);
            lblPackageName.Text = Server.HtmlEncode(packageName);
            lblPackagePrice.Text = packagePrice.ToString("N2", CultureInfo.InvariantCulture);
            bool isCustomMenu = Session["IsCustomMenu"] != null && Convert.ToBoolean(Session["IsCustomMenu"]);
            customMenuRow.Visible = isCustomMenu;
            if (isCustomMenu)
                lblCustomMenuItems.Text = Server.HtmlEncode(Convert.ToString(Session["CustomMenuItems"]));
            packageItemsRow.Visible = !isCustomMenu && Session["PackageItemsSnapshot"] != null;
            if (packageItemsRow.Visible)
                lblPackageItemsSnapshot.Text = Server.HtmlEncode(Convert.ToString(Session["PackageItemsSnapshot"]));
            lblPackagePriceSummary.Text = packagePrice.ToString("N2", CultureInfo.InvariantCulture);
            lblGuestCount.Text = Server.HtmlEncode(Convert.ToString(Session["Guests"]));
            lblBookingSubtotal.Text = total.ToString("N2", CultureInfo.InvariantCulture);
            lblBookingTotal.Text = total.ToString("N2", CultureInfo.InvariantCulture);
            txtCustomerName.Text = Convert.ToString(Session["CustomerName"]);
            txtCustomerPhone.Text = Convert.ToString(Session["CustomerPhone"]);
            txtCustomerEmail.Text = Convert.ToString(Session["CustomerEmail"]);

            if (string.IsNullOrWhiteSpace(lblSuggestions.Text))
            {
                lblSuggestions.Text = "None";
            }
        }

        protected void btnConfirm_Click(object sender, EventArgs e)
        {
            lblTermsError.Text = "";
            lblBookingError.Text = "";

            if (!chkTerms.Checked)
            {
                lblTermsError.Text = "Please agree to the Terms & Conditions.";
                return;
            }

            string name = Convert.ToString(Session["CustomerName"]);
            string phone = Convert.ToString(Session["CustomerPhone"]);
            string email = Convert.ToString(Session["CustomerEmail"]);
            if (name.Length == 0 || phone.Length == 0 || email.Length == 0)
            {
                lblBookingError.Text = "Enter your name, phone number, and email to continue.";
                return;
            }

            DateTime eventDate;
            TimeSpan eventTime;
            int guests;
            if (!DateTime.TryParseExact(Convert.ToString(Session["EventDate"]), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out eventDate) ||
                !TimeSpan.TryParse(Convert.ToString(Session["EventTime"]), CultureInfo.InvariantCulture, out eventTime) ||
                !int.TryParse(Convert.ToString(Session["Guests"]), out guests))
            {
                lblBookingError.Text = "Your event details have expired. Please enter them again.";
                return;
            }

            decimal totalAmount = Convert.ToDecimal(Session["BookingAmount"]);
            const string insertSql = @"INSERT INTO dbo.Bookings
                (CustomerName, CustomerEmail, CustomerPhone, EventType, EventDate, EventTime,
                 Guests, EventAddress, Suggestions, PackageID, PackageName, Amount, CustomMenuItems, PackageItemsSnapshot)
                VALUES (@CustomerName, @CustomerEmail, @CustomerPhone, @EventType, @EventDate,
                 @EventTime, @Guests, @EventAddress, @Suggestions, @PackageID, @PackageName, @Amount, @CustomMenuItems, @PackageItemsSnapshot);
                SELECT CAST(SCOPE_IDENTITY() AS INT);";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlCommand command = new SqlCommand(insertSql, connection))
                {
                    command.Parameters.Add("@CustomerName", SqlDbType.NVarChar, 150).Value = name;
                    command.Parameters.Add("@CustomerEmail", SqlDbType.NVarChar, 254).Value = email;
                    command.Parameters.Add("@CustomerPhone", SqlDbType.NVarChar, 30).Value = phone;
                    command.Parameters.Add("@EventType", SqlDbType.NVarChar, 80).Value = Convert.ToString(Session["EventType"]);
                    command.Parameters.Add("@EventDate", SqlDbType.Date).Value = eventDate.Date;
                    command.Parameters.Add("@EventTime", SqlDbType.Time).Value = eventTime;
                    command.Parameters.Add("@Guests", SqlDbType.Int).Value = guests;
                    command.Parameters.Add("@EventAddress", SqlDbType.NVarChar, 500).Value = Convert.ToString(Session["Address"]);
                    string suggestions = Convert.ToString(Session["Suggestions"]);
                    command.Parameters.Add("@Suggestions", SqlDbType.NVarChar, 2000).Value = string.IsNullOrWhiteSpace(suggestions) ? (object)DBNull.Value : suggestions;
                    bool isCustomMenu = Session["IsCustomMenu"] != null && Convert.ToBoolean(Session["IsCustomMenu"]);
                    command.Parameters.Add("@PackageID", SqlDbType.Int).Value = isCustomMenu ? (object)DBNull.Value : Convert.ToInt32(Session["PackageID"]);
                    command.Parameters.Add("@PackageName", SqlDbType.NVarChar, 120).Value = Convert.ToString(Session["PackageName"]);
                    string customMenuItems = isCustomMenu ? Convert.ToString(Session["CustomMenuItems"]) : null;
                    command.Parameters.Add("@CustomMenuItems", SqlDbType.NVarChar, 2000).Value = string.IsNullOrWhiteSpace(customMenuItems) ? (object)DBNull.Value : customMenuItems;
                    string packageItems = isCustomMenu ? null : Convert.ToString(Session["PackageItemsSnapshot"]);
                    command.Parameters.Add("@PackageItemsSnapshot", SqlDbType.NVarChar, 2000).Value = string.IsNullOrWhiteSpace(packageItems) ? (object)DBNull.Value : packageItems;
                    SqlParameter amount = command.Parameters.Add("@Amount", SqlDbType.Decimal);
                    amount.Precision = 12;
                    amount.Scale = 2;
                    amount.Value = totalAmount;
                    connection.Open();
                    Session["BookingId"] = Convert.ToInt32(command.ExecuteScalar());
                }
            }
            catch (SqlException)
            {
                lblBookingError.Text = "We could not save your booking. Please try again later.";
                return;
            }
            catch (InvalidOperationException)
            {
                lblBookingError.Text = "Booking storage is not configured. Please contact the site administrator.";
                return;
            }

            Session["CustomerName"] = name;
            Session["CustomerPhone"] = phone;
            Session["CustomerEmail"] = email;
            Session["BookingAmount"] = totalAmount;
            Session["BookingConfirmed"] = true;

            Response.Redirect("BookingConfirmation.aspx");
        }
    }
}
