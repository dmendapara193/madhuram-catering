
using System;
using System.IO;
using System.Web.UI.WebControls;

namespace MadhuramCatering.Admin
{
    public partial class AdminMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["AdminLogin"] == null ||
                Session["AdminLogin"].ToString() != "True")
            {
                Response.Redirect("~/Admin/AdminLogin.aspx");
                return;
            }

            SetActiveNavigation();

            if (!IsPostBack)
            {
                if (Session["AdminID"] != null)
                {
                    lblAdminName.Text = "Welcome, " + Server.HtmlEncode(Session["AdminID"].ToString());
                }
            }
        }

        private void SetActiveNavigation()
        {
            HyperLink[] links = { lnkDashboard, lnkBooking, lnkPackages, lnkMenuManagement, lnkCustomers, lnkPayments, lnkReports, lnkSettings };
            string currentPage = Path.GetFileName(Request.AppRelativeCurrentExecutionFilePath);
            foreach (HyperLink link in links)
            {
                bool isCurrent = string.Equals(Path.GetFileName(link.NavigateUrl), currentPage, StringComparison.OrdinalIgnoreCase);
                link.CssClass = isCurrent ? "sidebar-link active" : "sidebar-link";
                if (isCurrent)
                    link.Attributes["aria-current"] = "page";
                else
                    link.Attributes.Remove("aria-current");
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            Response.Redirect("~/Customer/Home.aspx");
        }
    }
}
