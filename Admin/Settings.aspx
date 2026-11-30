
<%@ Page Title="Settings" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="MadhuramCatering.Admin.Settings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-page">

        <div class="settings-header">
            <h2>Settings</h2>
            <p>Manage your admin profile and website information.</p>
        </div>

        <div class="settings-panel">

            <div class="settings-panel-header">
                <h3>Admin Profile</h3>
                <p>Update your administrator account details.</p>
            </div>

            <div class="settings-form-grid">

                <div class="settings-form-group">
                    <label>Admin Name</label>
                    <asp:TextBox ID="txtAdminName" runat="server"
                        CssClass="settings-input"
                        placeholder="Enter admin name">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group">
                    <label>Email Address</label>
                    <asp:TextBox ID="txtAdminEmail" runat="server"
                        CssClass="settings-input"
                        TextMode="Email"
                        placeholder="Enter email address">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group">
                    <label>Phone Number</label>
                    <asp:TextBox ID="txtAdminPhone" runat="server"
                        CssClass="settings-input"
                        TextMode="Phone"
                        placeholder="Enter phone number">
                    </asp:TextBox>
                </div>

            </div>

        </div>

        <div class="settings-panel">

            <div class="settings-panel-header">
                <h3>Website Information</h3>
                <p>Manage your catering business details.</p>
            </div>

            <div class="settings-form-grid">

                <div class="settings-form-group">
                    <label>Business Name</label>
                    <asp:TextBox ID="txtBusinessName" runat="server"
                        CssClass="settings-input"
                        placeholder="Enter business name">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group">
                    <label>Business Email</label>
                    <asp:TextBox ID="txtBusinessEmail" runat="server"
                        CssClass="settings-input"
                        TextMode="Email"
                        placeholder="Enter business email">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group">
                    <label>Contact Number</label>
                    <asp:TextBox ID="txtBusinessPhone" runat="server"
                        CssClass="settings-input"
                        TextMode="Phone"
                        placeholder="Enter contact number">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group settings-full-width">
                    <label>Business Address</label>
                    <asp:TextBox ID="txtBusinessAddress" runat="server"
                        CssClass="settings-input"
                        TextMode="MultiLine"
                        Rows="3"
                        placeholder="Enter business address">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group settings-full-width">
                    <label>About Business</label>
                    <asp:TextBox ID="txtAboutBusiness" runat="server"
                        CssClass="settings-input"
                        TextMode="MultiLine"
                        Rows="4"
                        placeholder="Enter a short description of your catering business">
                    </asp:TextBox>
                </div>

            </div>

        </div>

        <div class="settings-panel">

            <div class="settings-panel-header">
                <h3>Change Password</h3>
                <p>Update your admin account password.</p>
            </div>

            <div class="settings-form-grid">

                <div class="settings-form-group">
                    <label>Current Password</label>
                    <asp:TextBox ID="txtCurrentPassword" runat="server"
                        CssClass="settings-input"
                        TextMode="Password"
                        placeholder="Enter current password">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group">
                    <label>New Password</label>
                    <asp:TextBox ID="txtNewPassword" runat="server"
                        CssClass="settings-input"
                        TextMode="Password"
                        placeholder="Enter new password">
                    </asp:TextBox>
                </div>

                <div class="settings-form-group">
                    <label>Confirm New Password</label>
                    <asp:TextBox ID="txtConfirmPassword" runat="server"
                        CssClass="settings-input"
                        TextMode="Password"
                        placeholder="Confirm new password">
                    </asp:TextBox>
                </div>

            </div>

        </div>

        <div class="settings-actions">

            <asp:Button ID="btnSave" runat="server"
                Text="Save Settings"
                CssClass="settings-save-btn"
                OnClick="btnSave_Click" />

            <asp:Button ID="btnReset" runat="server"
                Text="Reset"
                CssClass="settings-reset-btn"
                OnClick="btnReset_Click" />

        </div>

        <asp:Label ID="lblSettingsMessage" runat="server"
            CssClass="settings-message">
        </asp:Label>

    </div>

</asp:Content>