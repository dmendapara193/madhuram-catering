<%@ Page Title="Create Menu"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="CreateMenu.aspx.cs"
    Inherits="MadhuramCatering.Customer.CreateMenu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <section class="menu-page create-menu-page">
        <div class="menu-banner">
            <div>
                <span class="menu-label">CUSTOM MENU</span>
                <h1>Create Your Perfect Menu</h1>
                <p>Select dishes from our categories and customize your catering experience.</p>
            </div>
            <img src="../Images/c1.jpg" alt="Catering food" />
        </div>

        <asp:Label ID="lblMenuLoadError" runat="server" CssClass="menu-error" />
        <section class="menu-category-carousel" aria-label="Food categories">
            <div class="menu-category-heading">
                <div>
                    <h2>Food Categories</h2>
                    <p>Explore our dishes</p>
                </div>
            </div>
            <div class="menu-category-row">
                <button type="button" class="menu-category-arrow menu-category-previous" aria-label="Previous food category" aria-controls="menuCategoryViewport">&#8592;</button>
                <div class="menu-category-viewport" id="menuCategoryViewport" tabindex="0" aria-label="Browse menu categories">
                    <div class="menu-category-track">
                        <asp:Repeater ID="rpCategoryLinks" runat="server">
                            <ItemTemplate>
                                <a class="menu-category-link" href='#category-<%#: Eval("CategoryID") %>' aria-label='View <%#: Eval("CategoryName") %> dishes'>
                                    <svg class="menu-category-icon" viewBox="0 0 32 32" aria-hidden="true" focusable="false">
                                        <path d="M6 17h20M8 17a8 8 0 0 0 16 0M10 23h12M11 7v5M16 5v7M21 7v5" />
                                    </svg>
                                    <span class="menu-category-name"><%#: Eval("CategoryName") %></span>
                                </a>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>
                <button type="button" class="menu-category-arrow menu-category-next" aria-label="Next food category" aria-controls="menuCategoryViewport">&#8594;</button>
            </div>
            <asp:Label ID="lblNoCategories" runat="server" CssClass="empty-menu" Text="Menu categories are being updated." Visible="false" />
        </section>

        <div class="menu-layout">

            <div class="food-section">
                <div class="food-items-scroll" id="foodItemsScroll" role="region" tabindex="0" aria-label="Food items">
                    <asp:Repeater ID="rpCategories" runat="server">
                    <ItemTemplate>
                        <section class="food-category" id='category-<%#: Eval("CategoryID") %>'>
                            <div class="food-section-heading">
                                <div>
                                    <span class="food-section-eyebrow">Explore Our Menu</span>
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
            </div>

            <aside class="selected-menu">
                <div class="selected-heading">
                    <div class="cart-icon" aria-hidden="true"><svg viewBox="0 0 32 32" focusable="false"><path d="M5 12h22l-2 15H7L5 12Zm3 0 2-6h12l2 6M11 17v5m5-5v5m5-5v5" /></svg></div>
                    <div><h3>Your Menu</h3><p id="selectedCount">No items selected</p></div>
                </div>
                <div class="selected-items" id="selectedItems" role="region" tabindex="0" aria-label="Selected dishes"><p class="empty-menu"><svg viewBox="0 0 32 32" aria-hidden="true" focusable="false"><path d="M5 15h22a11 11 0 0 1-22 0Zm3-1 2-6h12l2 6M12 19v2m8-2v2" /></svg><span>Add dishes to build your menu.</span></p></div>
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
                Array.prototype.forEach.call(document.querySelectorAll('.add-menu-item'), function (button) {
                    var card = button.closest('.food-card');
                    if (card) card.classList.toggle('is-selected', !!selected[button.dataset.item]);
                });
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
                if (!count) { var empty = document.createElement('p'); empty.className = 'empty-menu'; empty.innerHTML = '<svg viewBox="0 0 32 32" aria-hidden="true" focusable="false"><path d="M5 15h22a11 11 0 0 1-22 0Zm3-1 2-6h12l2 6M12 19v2m8-2v2" /></svg><span>Add dishes to build your menu.</span>'; container.appendChild(empty); }
                document.getElementById('selectedCount').textContent = count + (count === 1 ? ' item selected' : ' items selected');
                hiddenItems.value = Object.keys(selected).map(function (id) { return id + ':' + selected[id]; }).join(',');
                window.updateMenuTotals(perGuest);
                if (window.refreshMenuStickyPosition) window.refreshMenuStickyPosition();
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
    <script type="text/javascript">
        (function () {
            var carousel = document.querySelector('.menu-category-carousel');
            if (!carousel) return;
            var viewport = carousel.querySelector('.menu-category-viewport');
            var track = carousel.querySelector('.menu-category-track');
            var links = Array.prototype.slice.call(carousel.querySelectorAll('.menu-category-link'));
            var previous = carousel.querySelector('.menu-category-previous');
            var next = carousel.querySelector('.menu-category-next');
            if (!viewport || !track || !links.length) {
                if (previous) previous.disabled = true;
                if (next) next.disabled = true;
                return;
            }

            var activeIndex = 0;
            var categoryWidth = 190;

            function slotsForWidth() {
                if (window.innerWidth <= 700) return 2;
                if (window.innerWidth <= 900) return 3;
                return 5;
            }

            function updateArrows() {
                var maxScroll = Math.max(0, viewport.scrollWidth - viewport.clientWidth);
                if (previous) previous.disabled = maxScroll <= 1 || viewport.scrollLeft <= 1;
                if (next) next.disabled = maxScroll <= 1 || viewport.scrollLeft >= maxScroll - 1;
            }

            function measureCarousel() {
                var viewportWidth = viewport.clientWidth;
                if (!viewportWidth) return;
                var slots = slotsForWidth();
                var minimum = slots === 2 ? 110 : slots === 3 ? 150 : 180;
                categoryWidth = Math.min(200, Math.max(minimum, Math.floor(viewportWidth / slots)));
                track.style.setProperty('--menu-category-width', categoryWidth + 'px');
                track.classList.toggle('is-overflowing', links.length * categoryWidth > viewportWidth + 1);
                updateArrows();
            }

            function scrollToCategory(link, smooth) {
                var linkBounds = link.getBoundingClientRect();
                var viewportBounds = viewport.getBoundingClientRect();
                var maxScroll = Math.max(0, viewport.scrollWidth - viewport.clientWidth);
                var target = viewport.scrollLeft + linkBounds.left + linkBounds.width / 2 - (viewportBounds.left + viewport.clientWidth / 2);
                target = Math.max(0, Math.min(maxScroll, target));
                viewport.scrollTo({ left: target, behavior: smooth ? 'smooth' : 'auto' });
            }

            function selectCategory(index, smooth) {
                if (index < 0 || index >= links.length) return;
                activeIndex = index;
                links.forEach(function (link, itemIndex) {
                    var selected = itemIndex === activeIndex;
                    link.classList.toggle('is-active', selected);
                    if (selected) link.setAttribute('aria-current', 'location');
                    else link.removeAttribute('aria-current');
                });
                scrollToCategory(links[activeIndex], smooth);
            }

            function iconPathForCategory(name) {
                var value = name.toLowerCase();
                if (/dessert|sweet|cake/.test(value)) return 'M5 14h22l-2 11H7L5 14Zm3 0 2-5h12l2 5M12 9V5m8 4V5';
                if (/bread|naan|roti/.test(value)) return 'M5 18c0-5 4-9 11-9s11 4 11 9v5H5v-5Zm5-5 2 2m4-3 2 2m3 1 2 2';
                if (/rice|grain|biryani/.test(value)) return 'M5 18h22a11 11 0 0 1-22 0Zm4-4c1-2 2-2 3 0m2-3c1-2 2-2 3 0m2 3c1-2 2-2 3 0';
                if (/soup|lentil|legume|dal/.test(value)) return 'M5 17h22a11 11 0 0 1-22 0Zm5-5c1-2 2-2 3 0m4-3c1-2 2-2 3 0M16 5v2';
                if (/starter|snack|appetizer/.test(value)) return 'M6 18h20l-2 6H8l-2-6Zm3-3 3-7m4 7V6m4 9-3-7';
                return 'M6 17h20M8 17a8 8 0 0 0 16 0M10 23h12M11 7v5M16 5v7M21 7v5';
            }

            links.forEach(function (link, index) {
                var name = link.querySelector('.menu-category-name');
                var iconPath = link.querySelector('.menu-category-icon path');
                if (name && iconPath) iconPath.setAttribute('d', iconPathForCategory(name.textContent || ''));
                link.addEventListener('click', function () { selectCategory(index, true); });
                link.addEventListener('keydown', function (event) {
                    var nextIndex = event.key === 'ArrowRight' ? index + 1 : event.key === 'ArrowLeft' ? index - 1 : -1;
                    if (nextIndex >= 0 && nextIndex < links.length) {
                        event.preventDefault();
                        scrollToCategory(links[nextIndex], true);
                        links[nextIndex].focus();
                    }
                });
            });

            if (previous) previous.addEventListener('click', function () {
                viewport.scrollBy({ left: -categoryWidth, behavior: 'smooth' });
            });
            if (next) next.addEventListener('click', function () {
                viewport.scrollBy({ left: categoryWidth, behavior: 'smooth' });
            });
            viewport.addEventListener('scroll', updateArrows, { passive: true });

            function selectFromHash(smooth) {
                var hashIndex = links.findIndex(function (link) {
                    return link.getAttribute('href') === window.location.hash;
                });
                if (hashIndex >= 0) selectCategory(hashIndex, smooth);
            }

            function syncCategoryWithScroll() {
                var page = document.querySelector('.create-menu-page');
                if (!page) return;
                var sections = Array.prototype.slice.call(page.querySelectorAll('.food-category'));
                if (!sections.length) return;
                var scrollArea = page.querySelector('.food-items-scroll');
                var offset = scrollArea ? scrollArea.getBoundingClientRect().top + 24 : 106;
                var visibleIndex = 0;
                sections.forEach(function (section, index) {
                    if (section.getBoundingClientRect().top <= offset) visibleIndex = index;
                });
                selectCategory(visibleIndex, false);
            }

            measureCarousel();
            var initialIndex = links.findIndex(function (link) {
                return link.getAttribute('href') === window.location.hash;
            });
            var defaultIndex = 0;
            selectCategory(initialIndex >= 0 ? initialIndex : defaultIndex, false);
            window.addEventListener('hashchange', function () { selectFromHash(true); });
            window.addEventListener('scroll', syncCategoryWithScroll, { passive: true });
            var foodItemsScroll = document.getElementById('foodItemsScroll');
            if (foodItemsScroll) foodItemsScroll.addEventListener('scroll', syncCategoryWithScroll, { passive: true });
            window.addEventListener('resize', function () {
                measureCarousel();
                scrollToCategory(links[activeIndex], false);
                updateArrows();
                syncCategoryWithScroll();
            });
        })();
    </script>
    <script type="text/javascript">
        (function () {
            var page = document.querySelector('.create-menu-page');
            var header = document.querySelector('.header');
            var panel = page && page.querySelector('.selected-menu');
            if (!page || !header || !panel) return;

            window.refreshMenuStickyPosition = function () {
                var headerTop = parseFloat(window.getComputedStyle(header).top) || 0;
                var stickyOffset = Math.ceil(header.getBoundingClientRect().height + headerTop + 16);
                page.style.setProperty('--create-menu-sticky-offset', stickyOffset + 'px');
                var availableHeight = window.innerHeight - stickyOffset - 16;
                var canStick = window.innerWidth >= 1000 && window.innerHeight >= 760 && panel.getBoundingClientRect().height <= availableHeight;
                panel.classList.toggle('is-sticky-enabled', canStick);
            };

            window.addEventListener('resize', window.refreshMenuStickyPosition);
            window.addEventListener('load', window.refreshMenuStickyPosition);
            window.refreshMenuStickyPosition();
        })();
    </script>
</asp:Content>
