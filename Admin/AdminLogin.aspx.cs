
using System;

namespace MadhuramCatering.Admin
{
    public partial class AdminLogin : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                lblMessage.Text = "";
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            Page.Validate("LoginGroup");

            if (!Page.IsValid)
            {
                return;
            }

            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text.Trim();

            if (username == "student" && password == "student123")
            {
                Session.Clear();

                Session["StudentLogin"] = true;
                Session["StudentID"] = username;
                Session["UserType"] = "Student";

                Response.Redirect("~/Customer/Home.aspx");
            }
            else if (username == "admin" && password == "admin123")
            {
                Session.Clear();

                Session["AdminLogin"] = true;
                Session["AdminID"] = username;
                Session["UserType"] = "Admin";

                Response.Redirect("~/Admin/Dashboard.aspx");
            }
            else
            {
                lblMessage.Text = "Invalid username or password.";
            }
        }
    }
}