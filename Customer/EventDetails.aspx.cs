using System;
using System.Globalization;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class EventDetails : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["CustomerUserID"] == null)
            {
                Response.Redirect("CustomerLogin.aspx?required=1");
                return;
            }

            bool isCustomMenu = Session["IsCustomMenu"] != null && Convert.ToBoolean(Session["IsCustomMenu"]);
            if ((Session["PackageID"] == null && !isCustomMenu) || Session["PackagePrice"] == null)
            {
                Response.Redirect("Packages.aspx");
                return;
            }

            lblPackageName.Text = Server.HtmlEncode(Convert.ToString(Session["PackageName"]));
            decimal pricePerPerson = Convert.ToDecimal(Session["PackagePrice"]);
            lblPricePerPerson.Text = pricePerPerson.ToString("N2", CultureInfo.InvariantCulture);
            int existingGuests;
            if (int.TryParse(txtGuests.Text, out existingGuests) && existingGuests > 0)
            {
                lblEstimatedTotal.Text = (pricePerPerson * existingGuests).ToString("N2", CultureInfo.InvariantCulture);
            }
        }

        protected void btnContinue_Click(object sender, EventArgs e)
        {
            bool isValid = true;

            errEventDate.Text = "";
            errEventTime.Text = "";
            errEventType.Text = "";
            errGuests.Text = "";
            errAddress.Text = "";

            DateTime eventDate;

            if (string.IsNullOrWhiteSpace(txtEventDate.Text))
            {
                errEventDate.Text = "Please select event date.";
                isValid = false;
            }
            else if (!DateTime.TryParseExact(
                txtEventDate.Text,
                "yyyy-MM-dd",
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out eventDate))
            {
                errEventDate.Text = "Please enter a valid date.";
                isValid = false;
            }
            else if (eventDate.Date < DateTime.Today)
            {
                errEventDate.Text = "Event date cannot be in the past.";
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(txtEventTime.Text))
            {
                errEventTime.Text = "Please select event time.";
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(ddlEventType.SelectedValue))
            {
                errEventType.Text = "Please select event type.";
                isValid = false;
            }

            int guests = 0;

            if (string.IsNullOrWhiteSpace(txtGuests.Text))
            {
                errGuests.Text = "Please enter number of guests.";
                isValid = false;
            }
            else if (!int.TryParse(txtGuests.Text, out guests))
            {
                errGuests.Text = "Please enter a valid number.";
                isValid = false;
            }
            else if (guests < 1 || guests > 10000)
            {
                errGuests.Text = "Number of guests must be between 1 and 10000.";
                isValid = false;
            }
            else if (guests < Convert.ToInt32(Session["PackageMinGuests"]) || guests > Convert.ToInt32(Session["PackageMaxGuests"]))
            {
                errGuests.Text = "The selected package supports " + Session["PackageMinGuests"] + " to " + Session["PackageMaxGuests"] + " guests.";
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(txtAddress.Text))
            {
                errAddress.Text = "Please enter event address.";
                isValid = false;
            }

            if (isValid)
            {
                decimal total = Convert.ToDecimal(Session["PackagePrice"]) * guests;
                Session["BookingAmount"] = total;
                Session["BookingId"] = null;
                Session["BookingConfirmed"] = null;
                Session["EventDate"] = txtEventDate.Text;
                Session["EventTime"] = txtEventTime.Text;
                Session["EventType"] = ddlEventType.SelectedValue;
                Session["Guests"] = txtGuests.Text;
                Session["Address"] = txtAddress.Text;
                Session["Suggestions"] = txtSuggestions.Text;

                Response.Redirect("ReviewOrder.aspx");
            }
        }
    }
}
