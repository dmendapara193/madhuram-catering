using System;
using System.Data.SqlClient;
using System.Net.Mail;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class CustomerRegister : Page
    {
        protected void btnRegister_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string password = txtPassword.Text;
            if (name.Length == 0 || email.Length == 0 || phone.Length == 0 || password.Length == 0)
            {
                lblMessage.Text = "Complete all fields to create your account.";
                return;
            }
            if (name.Length > 150 || email.Length > 254 || phone.Length > 30)
            {
                lblMessage.Text = "One or more fields are too long.";
                return;
            }
            try
            {
                MailAddress parsedEmail = new MailAddress(email);
                if (!string.Equals(parsedEmail.Address, email, StringComparison.OrdinalIgnoreCase))
                    throw new FormatException();
            }
            catch (FormatException)
            {
                lblMessage.Text = "Enter a valid email address.";
                return;
            }
            if (password.Length < 8)
            {
                lblMessage.Text = "Choose a password with at least 8 characters.";
                return;
            }
            if (!string.Equals(password, txtConfirmPassword.Text, StringComparison.Ordinal))
            {
                lblMessage.Text = "The passwords do not match.";
                return;
            }

            try
            {
                CustomerAccounts.Register(name, email, phone, password);
                int customerId;
                string storedName, storedPhone;
                if (!CustomerAccounts.TryLogin(email, password, out customerId, out storedName, out storedPhone))
                {
                    lblMessage.Text = "Your account was created. Please log in to continue.";
                    return;
                }
                Session["CustomerUserID"] = customerId;
                Session["CustomerName"] = storedName;
                Session["CustomerEmail"] = email;
                Session["CustomerPhone"] = storedPhone;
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
                }
                else
                {
                    Response.Redirect("Packages.aspx", false);
                }
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2601 || ex.Number == 2627)
                    lblMessage.Text = "An account with this email already exists. Please log in.";
                else
                    lblMessage.Text = "Could not create the account. Check the database and try again.";
            }
            catch (InvalidOperationException)
            {
                lblMessage.Text = "Database connection is unavailable. Check the Catering database connection.";
            }
        }
    }
}
