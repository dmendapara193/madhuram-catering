using System;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class BookingConfirmation : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["CustomerUserID"] == null)
            {
                Response.Redirect("CustomerLogin.aspx?required=1");
                return;
            }

            if (Session["BookingConfirmed"] == null ||
                Session["BookingConfirmed"].ToString() != "True")
            {
                Response.Redirect("ReviewOrder.aspx");
                return;
            }

            if (!IsPostBack)
            {
                lblBookingId.Text = Server.HtmlEncode(Convert.ToString(Session["BookingId"]));
                lblCustomerName.Text = Server.HtmlEncode(Convert.ToString(Session["CustomerName"]));
                lblEventType.Text = Server.HtmlEncode(Convert.ToString(Session["EventType"]));
                lblEventDate.Text = Server.HtmlEncode(Convert.ToString(Session["EventDate"]));
                lblGuests.Text = Server.HtmlEncode(Convert.ToString(Session["Guests"]));
                lblAmount.Text = "₹" + Convert.ToDecimal(Session["BookingAmount"]).ToString("N2");
            }
        }
    }
}
