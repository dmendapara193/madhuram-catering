using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class CreateMenu : Page
    {
        private sealed class MenuCategory
        {
            public int CategoryID { get; set; }
            public string CategoryName { get; set; }
            public string Icon { get; set; }
            public List<MenuDish> Dishes { get; set; }
            public int DishCount { get { return Dishes.Count; } }
        }

        private sealed class MenuDish
        {
            public int ItemID { get; set; }
            public string ItemName { get; set; }
            public decimal Price { get; set; }
            public string Description { get; set; }
            public string ImagePath { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["CustomerUserID"] == null)
            {
                Session["PendingCustomMenu"] = true;
                Response.Redirect("CustomerLogin.aspx?required=1");
                return;
            }

            BindMenu();
            if (!IsPostBack)
            {
                Session.Remove("IsCustomMenu");
                Session.Remove("CustomMenuItems");
                Session.Remove("PackageItemsSnapshot");
                txtGuests.Text = "50";
            }
        }

        private void BindMenu()
        {
            List<MenuCategory> categories = new List<MenuCategory>();
            Dictionary<int, MenuCategory> byId = new Dictionary<int, MenuCategory>();
            const string sql = @"SELECT c.CategoryID, c.CategoryName, c.Icon,
                    i.ItemID, i.ItemName, i.Price, i.Description,
                    CASE WHEN i.ImagePath IS NULL OR i.ImagePath=N'' THEN N'~/Images/c1.jpg'
                         WHEN i.ImagePath LIKE N'~/%' THEN i.ImagePath
                         ELSE N'~/Images/' + i.ImagePath END AS ImagePath
                FROM dbo.FoodCategories c
                INNER JOIN dbo.FoodItems i ON i.CategoryID=c.CategoryID
                WHERE c.IsActive=1 AND i.IsAvailable=1
                ORDER BY c.CategoryName, i.ItemName;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlCommand command = new SqlCommand(sql, connection))
                {
                    connection.Open();
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            int categoryId = Convert.ToInt32(reader["CategoryID"]);
                            MenuCategory category;
                            if (!byId.TryGetValue(categoryId, out category))
                            {
                                category = new MenuCategory
                                {
                                    CategoryID = categoryId,
                                    CategoryName = Convert.ToString(reader["CategoryName"]),
                                    Icon = Convert.ToString(reader["Icon"]),
                                    Dishes = new List<MenuDish>()
                                };
                                byId.Add(categoryId, category);
                                categories.Add(category);
                            }
                            category.Dishes.Add(new MenuDish
                            {
                                ItemID = Convert.ToInt32(reader["ItemID"]),
                                ItemName = Convert.ToString(reader["ItemName"]),
                                Price = Convert.ToDecimal(reader["Price"]),
                                Description = Convert.ToString(reader["Description"]),
                                ImagePath = Convert.ToString(reader["ImagePath"])
                            });
                        }
                    }
                }
                lblMenuLoadError.Text = "";
                rpCategoryLinks.DataSource = categories;
                rpCategoryLinks.DataBind();
                rpCategories.DataSource = categories;
                rpCategories.DataBind();
                lblNoCategories.Visible = categories.Count == 0;
                lblNoDishes.Visible = categories.Count == 0;
            }
            catch (SqlException)
            {
                rpCategoryLinks.DataSource = null;
                rpCategoryLinks.DataBind();
                rpCategories.DataSource = null;
                rpCategories.DataBind();
                lblNoCategories.Visible = false;
                lblNoDishes.Visible = false;
                lblMenuLoadError.Text = "Menu categories are unavailable. Run the updated CateringDatabase.sql script and try again.";
            }
            catch (InvalidOperationException)
            {
                lblMenuLoadError.Text = "The menu database connection is unavailable.";
            }
        }

        protected void btnContinue_Click(object sender, EventArgs e)
        {
            lblMenuError.Text = "";
            int guests;
            if (!int.TryParse(txtGuests.Text, out guests) || guests < 1 || guests > 10000)
            {
                lblMenuError.Text = "Enter a guest count between 1 and 10000.";
                return;
            }

            Dictionary<int, int> selections = new Dictionary<int, int>();
            string[] entries = (hdnMenuItems.Value ?? "").Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
            foreach (string entry in entries)
            {
                string[] parts = entry.Split(':');
                int itemId, quantity;
                if (parts.Length != 2 || !int.TryParse(parts[0], out itemId) || itemId < 1 ||
                    !int.TryParse(parts[1], out quantity) || quantity < 1 || quantity > 100 || selections.ContainsKey(itemId))
                {
                    lblMenuError.Text = "The menu selection is invalid. Please select your dishes again.";
                    return;
                }
                selections.Add(itemId, quantity);
            }
            if (selections.Count == 0)
            {
                lblMenuError.Text = "Please add at least one dish to your menu.";
                return;
            }

            try
            {
                Dictionary<int, MenuDish> availableDishes = LoadAvailableDishes();
                decimal subtotalPerGuest = 0m;
                List<string> selectedNames = new List<string>();
                foreach (KeyValuePair<int, int> selection in selections)
                {
                    MenuDish dish;
                    if (!availableDishes.TryGetValue(selection.Key, out dish))
                    {
                        lblMenuError.Text = "One of your selected dishes is no longer available. Please refresh the menu.";
                        return;
                    }
                    subtotalPerGuest += dish.Price * selection.Value;
                    selectedNames.Add(dish.ItemName + " × " + selection.Value.ToString(CultureInfo.InvariantCulture));
                }

                decimal servicePerGuest = decimal.Round(subtotalPerGuest * 0.07m, 2, MidpointRounding.AwayFromZero);
                decimal taxPerGuest = decimal.Round((subtotalPerGuest + servicePerGuest) * 0.05m, 2, MidpointRounding.AwayFromZero);
                decimal pricePerGuest = subtotalPerGuest + servicePerGuest + taxPerGuest;
                Session["IsCustomMenu"] = true;
                Session["CustomMenuItems"] = string.Join("; ", selectedNames);
                Session["PackageID"] = 0;
                Session["PackageName"] = "Custom Menu";
                Session["PackagePrice"] = pricePerGuest;
                Session["PackageMinGuests"] = 1;
                Session["PackageMaxGuests"] = 10000;
                Session["BookingAmount"] = pricePerGuest * guests;
                Session["Guests"] = guests.ToString(CultureInfo.InvariantCulture);
                Response.Redirect("EventDetails.aspx");
            }
            catch (SqlException)
            {
                lblMenuError.Text = "Could not verify the selected dishes. Please try again.";
            }
            catch (InvalidOperationException)
            {
                lblMenuError.Text = "The menu database connection is unavailable.";
            }
        }

        private Dictionary<int, MenuDish> LoadAvailableDishes()
        {
            const string sql = @"SELECT i.ItemID, i.ItemName, i.Price
                FROM dbo.FoodItems i INNER JOIN dbo.FoodCategories c ON c.CategoryID=i.CategoryID
                WHERE i.IsAvailable=1 AND c.IsActive=1;";
            Dictionary<int, MenuDish> dishes = new Dictionary<int, MenuDish>();
            using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                connection.Open();
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        int id = Convert.ToInt32(reader["ItemID"]);
                        dishes.Add(id, new MenuDish
                        {
                            ItemID = id,
                            ItemName = Convert.ToString(reader["ItemName"]),
                            Price = Convert.ToDecimal(reader["Price"])
                        });
                    }
                }
            }
            return dishes;
        }
    }
}
