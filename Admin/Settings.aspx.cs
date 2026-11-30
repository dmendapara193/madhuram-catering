
using System;
using System.Web.UI;

namespace MadhuramCatering.Admin
{
    public partial class Settings : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadSettings();
            }
        }

        private void LoadSettings()
        {
            if (Session["AdminID"] != null)
            {
                txtAdminName.Text = Session["AdminID"].ToString();
            }

            txtAdminEmail.Text = "";
            txtAdminPhone.Text = "";

            txtBusinessName.Text = "Madhuram Catering Services";
            txtBusinessEmail.Text = "";
            txtBusinessPhone.Text = "";
            txtBusinessAddress.Text = "";
            txtAboutBusiness.Text = "";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtAdminName.Text) ||
                string.IsNullOrWhiteSpace(txtAdminEmail.Text) ||
                string.IsNullOrWhiteSpace(txtBusinessName.Text))
            {
                lblSettingsMessage.Text =
                    "Please fill in the required fields.";
                return;
            }

            if (txtNewPassword.Text != txtConfirmPassword.Text)
            {
                lblSettingsMessage.Text =
                    "New password and confirm password do not match.";
                return;
            }

            if (!string.IsNullOrWhiteSpace(txtNewPassword.Text) &&
                string.IsNullOrWhiteSpace(txtCurrentPassword.Text))
            {
                lblSettingsMessage.Text =
                    "Please enter your current password.";
                return;
            }

            lblSettingsMessage.Text =
                "Settings validated. Connect the database to save changes.";
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            LoadSettings();
            lblSettingsMessage.Text = "";
        }
    }
}