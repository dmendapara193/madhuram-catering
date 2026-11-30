<%@ Page Title="Create Customer Account" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CustomerRegister.aspx.cs" Inherits="MadhuramCatering.Customer.CustomerRegister" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <section class="account-page">
        <div class="account-card">
            <h1>Create account</h1>
            <p>Register to place and manage catering bookings.</p>
            <asp:Label ID="lblMessage" runat="server" CssClass="account-message" />
            <div class="account-field"><label for="txtName">Full name</label><asp:TextBox ID="txtName" runat="server" MaxLength="150" CssClass="account-input" /></div>
            <div class="account-field"><label for="txtEmail">Email</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" MaxLength="254" CssClass="account-input" /></div>
            <div class="account-field"><label for="txtPhone">Phone</label><asp:TextBox ID="txtPhone" runat="server" MaxLength="30" CssClass="account-input" /></div>
            <div class="account-field"><label for="txtPassword">Password (at least 8 characters)</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="account-input" /></div>
            <div class="account-field"><label for="txtConfirmPassword">Confirm password</label><asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="account-input" /></div>
            <asp:Button ID="btnRegister" runat="server" Text="Create account" CssClass="account-submit" OnClick="btnRegister_Click" />
            <p class="account-switch">Already registered? <a href="CustomerLogin.aspx">Login</a></p>
        </div>
    </section>
</asp:Content>
