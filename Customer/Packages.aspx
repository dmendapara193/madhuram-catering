
<%@ Page Title="Packages"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="Packages.aspx.cs"
    Inherits="MadhuramCatering.Customer.Packages" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <section class="packages-section">

        <div class="packages-heading">
            <h1>PACKAGES</h1>
            <p>
                Choose the perfect package for your event
            </p>
        </div>

        <div class="packages-grid">
            <asp:Repeater ID="rptPackages" runat="server">
                <ItemTemplate>
                    <div class="package-card">
                        <img src='<%# ResolveUrl(Convert.ToString(Eval("PackageImageUrl"))) %>' alt='<%#: Eval("PackageName") %>' />
                        <div class="package-content">
                            <h3><%#: Eval("PackageName") %></h3>
                            <h2>₹<%#: Eval("PricePerPerson", "{0:N2}") %> <span>/ person</span></h2>
                            <p><%#: Eval("Description") %></p>
                            <p class="package-included-items"><strong>Included dishes:</strong> <%#: Eval("IncludedItems") %></p>
                            <p>Suitable for <%#: Eval("MinGuests") %>–<%#: Eval("MaxGuests") %> guests</p>
                            <div class="package-buttons">
                                <a class="book-package-btn" href='<%# "OrderSummary.aspx?packageId=" + Eval("PackageID") %>'>Book Now</a>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
        <asp:Label ID="lblPackageMessage" runat="server" CssClass="package-message" EnableViewState="false" />

    </section>

</asp:Content>
