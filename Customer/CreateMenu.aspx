<%@ Page Title="Create Menu"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="CreateMenu.aspx.cs"
    Inherits="MadhuramCatering.Customer.CreateMenu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <section class="menu-page">
        <div class="menu-banner">
            <div>
                <span class="menu-label">CUSTOM MENU</span>
                <h1>Create Your Perfect Menu</h1>
                <p>Select dishes from our categories and customize your catering experience.</p>
            </div>
            <img src="../Images/c1.jpg" alt="Catering food" />
        </div>

        <asp:Label ID="lblMenuLoadError" runat="server" CssClass="menu-error" />
        <div class="menu-layout">
            <aside class="category-box">
                <h3>Food Categories</h3>
                <p class="category-subtitle">Explore our dishes</p>
                <asp:Repeater ID="rpCategoryLinks" runat="server">
                    <ItemTemplate>
                        <a href='#category-<%#: Eval("CategoryID") %>'>
                            <span><%#: Eval("Icon") %></span> <%#: Eval("CategoryName") %>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoCategories" runat="server" CssClass="empty-menu" Text="Menu categories are being updated." Visible="false" />
            </aside>

            <div class="food-section">
                <asp:Repeater ID="rpCategories" runat="server">
                    <ItemTemplate>
                        <section class="food-category" id='category-<%#: Eval("CategoryID") %>'>
                            <div class="food-section-heading">
                                <div>
                                    <h2><%#: Eval("CategoryName") %></h2>
                                    <p>Choose from this category</p>
                                </div>
                                <span class="dish-count"><%#: Eval("DishCount") %> <%# Convert.ToInt32(Eval("DishCount")) == 1 ? "Dish" : "Dishes" %></span>
                            </div>
                            <div class="food-grid">
                                <asp:Repeater ID="rpDishes" runat="server" DataSource='<%# Eval("Dishes") %>'>
                                    <ItemTemplate>
                                        <div class="food-card">
                                            <div class="food-image">
                                                <img src='<%# ResolveUrl(Convert.ToString(Eval("ImagePath"))) %>' alt='<%#: Eval("ItemName") %>' />
                                            </div>
                                            <div class="food-info">
                                                <div class="food-title">
                                                    <h3><%#: Eval("ItemName") %></h3>
                                                </div>
                                                <p><%#: Eval("Description") %></p>
                                                <div class="food-bottom">
                                                    <h4>₹<%#: Eval("Price", "{0:N2}") %> <small>/ plate</small></h4>
                                                    <button type="button" class="add-menu-item"
                                                        data-item='<%#: Eval("ItemID") %>'
                                                        data-name='<%#: Eval("ItemName") %>'
                                                        data-price='<%#: Eval("Price", "{0:0.00}") %>'>+ Add</button>
                                                </div>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>
                        </section>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoDishes" runat="server" CssClass="empty-menu" Text="No dishes are currently available." Visible="false" />
            </div>

            <aside class="selected-menu">
                <div class="selected-heading">
                    <div class="cart-icon">🛒</div>
                    <div><h3>Your Menu</h3><p id="selectedCount">No items selected</p></div>
                </div>
                <div class="selected-items" id="selectedItems"><p class="empty-menu">Add dishes to build your menu.</p></div>
                <asp:HiddenField ID="hdnMenuItems" runat="server" />
                <asp:Label ID="lblMenuError" runat="server" CssClass="menu-error" />
                <div class="guest-box">
                    <label for="<%= txtGuests.ClientID %>">Number of Guests</label>
                    <asp:TextBox ID="txtGuests" runat="server" Text="50" TextMode="Number" CssClass="guest-input" min="1" max="10000" oninput="updateMenuTotals()" />
                </div>
                <div class="price-details">
                    <h3>Price Details</h3>
                    <div class="price-row"><span>Subtotal</span><strong id="menuSubtotal">₹0.00</strong></div>
                    <div class="price-row"><span>Service Charge (7%)</span><strong id="menuService">₹0.00</strong></div>
                    <div class="price-row"><span>Taxes (5%)</span><strong id="menuTax">₹0.00</strong></div>
                    <div class="price-total"><span>Total</span><strong id="menuTotal">₹0.00</strong></div>
                    <p class="price-note">Final total is based on selected dishes and guest count.</p>
                    <asp:Button ID="btnContinue" runat="server" Text="Continue to Order →" CssClass="continue-btn" OnClick="btnContinue_Click" OnClientClick="return validateCustomMenu();" />
                </div>
            </aside>
        </div>
    </section>

    <script type="text/javascript">
        (function () {
            var selected = {};
            var guestInput = document.getElementById('<%= txtGuests.ClientID %>');
            var hiddenItems = document.getElementById('<%= hdnMenuItems.ClientID %>');
            var itemNames = {};
            var itemPrices = {};

            Array.prototype.forEach.call(document.querySelectorAll('.add-menu-item'), function (button) {
                itemNames[button.dataset.item] = button.dataset.name;
                itemPrices[button.dataset.item] = Number(button.dataset.price);
                button.addEventListener('click', function () {
                    var id = button.dataset.item;
                    if ((selected[id] || 0) >= 100) { alert('You can add up to 100 servings of each dish.'); return; }
                    selected[id] = (selected[id] || 0) + 1;
                    renderMenu();
                });
            });

            function money(value) {
                return '₹' + value.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            }

            function renderMenu() {
                var container = document.getElementById('selectedItems');
                var count = 0;
                var perGuest = 0;
                container.textContent = '';
                Object.keys(selected).forEach(function (id) {
                    var quantity = selected[id];
                    count += quantity;
                    perGuest += itemPrices[id] * quantity;
                    var row = document.createElement('div'); row.className = 'selected-item';
                    var details = document.createElement('div'); details.className = 'selected-details';
                    var title = document.createElement('h4'); title.textContent = itemNames[id];
                    var price = document.createElement('p'); price.textContent = money(itemPrices[id]) + ' × ' + quantity;
                    details.appendChild(title); details.appendChild(price);
                    var amount = document.createElement('strong'); amount.textContent = money(itemPrices[id] * quantity);
                    var remove = document.createElement('button'); remove.type = 'button'; remove.className = 'remove-menu-item'; remove.textContent = '−';
                    remove.setAttribute('aria-label', 'Remove one ' + itemNames[id]);
                    remove.addEventListener('click', function () { if (selected[id] <= 1) delete selected[id]; else selected[id]--; renderMenu(); });
                    row.appendChild(details); row.appendChild(amount); row.appendChild(remove); container.appendChild(row);
                });
                if (!count) { var empty = document.createElement('p'); empty.className = 'empty-menu'; empty.textContent = 'Add dishes to build your menu.'; container.appendChild(empty); }
                document.getElementById('selectedCount').textContent = count + (count === 1 ? ' item selected' : ' items selected');
                hiddenItems.value = Object.keys(selected).map(function (id) { return id + ':' + selected[id]; }).join(',');
                window.updateMenuTotals(perGuest);
            }

            window.updateMenuTotals = function (knownPerGuest) {
                var perGuest = typeof knownPerGuest === 'number' ? knownPerGuest : Object.keys(selected).reduce(function (sum, id) { return sum + itemPrices[id] * selected[id]; }, 0);
                var guests = parseInt(guestInput.value, 10) || 0;
                var servicePerGuest = Math.round(perGuest * 0.07 * 100) / 100;
                var taxPerGuest = Math.round((perGuest + servicePerGuest) * 0.05 * 100) / 100;
                document.getElementById('menuSubtotal').textContent = money(perGuest * guests);
                document.getElementById('menuService').textContent = money(servicePerGuest * guests);
                document.getElementById('menuTax').textContent = money(taxPerGuest * guests);
                document.getElementById('menuTotal').textContent = money((perGuest + servicePerGuest + taxPerGuest) * guests);
            };

            window.validateCustomMenu = function () {
                var guests = parseInt(guestInput.value, 10);
                if (!Object.keys(selected).length) { alert('Add at least one dish to your menu.'); return false; }
                if (!guests || guests < 1 || guests > 10000) { alert('Enter a guest count between 1 and 10000.'); return false; }
                return true;
            };
            renderMenu();
        })();
    </script>
</asp:Content>
