using System;
using System.Data.SqlClient;
using System.Net.Mail;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class CustomerLogin : Page
    {
        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;
            if (email.Length == 0 || password.Length == 0)
            {
                lblMessage.Text = "Enter your email and password.";
                return;
            }

            try
            {
                int customerId;
                string name, phone;
                if (!CustomerAccounts.TryLogin(email, password, out customerId, out name, out phone))
                {
                    lblMessage.Text = "Email or password is incorrect.";
                    return;
                }
                Session["CustomerUserID"] = customerId;
                Session["CustomerName"] = name;
                Session["CustomerEmail"] = email;
                Session["CustomerPhone"] = phone;
                ContinueBooking();
            }
            catch (SqlException)
            {
                lblMessage.Text = "Customer accounts are not ready. Run the updated CateringDatabase.sql script, then try again.";
            }
            catch (InvalidOperationException)
            {
                lblMessage.Text = "Database connection is unavailable. Check the Catering database connection.";
            }
        }

        private void ContinueBooking()
        {
            if (Session["PendingCustomMenu"] != null)
            {
                Session.Remove("PendingCustomMenu");
                Response.Redirect("CreateMenu.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            int packageId;
            if (Session["PendingPackageID"] != null && int.TryParse(Convert.ToString(Session["PendingPackageID"]), out packageId))
            {
                Session.Remove("PendingPackageID");
                Response.Redirect("OrderSummary.aspx?packageId=" + packageId, false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            Response.Redirect("Packages.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
