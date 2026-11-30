using System;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class CustomerLogout : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string[] keys = { "CustomerUserID", "CustomerName", "CustomerEmail", "CustomerPhone", "PendingPackageID", "PendingCustomMenu", "IsCustomMenu", "CustomMenuItems", "PackageItemsSnapshot", "PackageID", "PackageName", "PackagePrice", "PackageMinGuests", "PackageMaxGuests", "BookingAmount", "EventDate", "EventTime", "EventType", "Guests", "Address", "Suggestions", "BookingId", "BookingConfirmed" };
            foreach (string key in keys) Session.Remove(key);
            Response.Redirect("Home.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
