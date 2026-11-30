
<%@ Page Title="Order Summary"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="OrderSummary.aspx.cs"
    Inherits="MadhuramCatering.Customer.OrderSummary" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <section class="order-page">
        <a href="Packages.aspx" class="back-menu-btn">← Back to Packages</a>

        <div class="order-heading">
            <h1>Order Summary</h1>
            <p>Review your selected catering package before continuing</p>
        </div>

        <div class="order-layout">

            <div class="order-items">
                <div class="order-item">
                    <asp:Image ID="imgPackage" runat="server" AlternateText="Catering package" />
                    <div class="order-item-info">
                        <h3><asp:Label ID="lblPackageName" runat="server" /></h3>
                        <p><asp:Label ID="lblPackageDescription" runat="server" /></p>
                        <p class="order-included-items"><strong>Included dishes:</strong> <asp:Label ID="lblPackageItems" runat="server" /></p>
                        <span>₹<asp:Label ID="lblPackagePrice" runat="server" /> / person</span>
                    </div>
                    <div class="item-quantity"><span><asp:Label ID="lblGuestRange" runat="server" /></span></div>
                </div>
            </div>

            <aside class="order-price">

                <h2>Price Details</h2>
                <p>Final price is calculated from the package rate and your guest count.</p>

                <p class="summary-note">
                    Final amount will depend on your guest count.
                </p>

                    <a href="EventDetails.aspx"
                    class="order-continue">
                    Continue
                    <span>→</span>
                </a>

            </aside>

        </div>

    </section>

</asp:Content>
