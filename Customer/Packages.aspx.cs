using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace MadhuramCatering.Customer
{
    public partial class Packages : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadPackages();
            }
        }

        private void LoadPackages()
        {
            const string sql = @"SELECT PackageID, PackageName, Description, PricePerPerson,
                CASE WHEN PackageImagePath IS NULL OR PackageImagePath=N'' THEN N'~/Images/c2.jpg'
                     WHEN PackageImagePath LIKE N'~/%' THEN PackageImagePath
                     ELSE N'~/Images/' + PackageImagePath END AS PackageImageUrl,
                COALESCE(STUFF((SELECT N', ' + i.ItemName
                    FROM dbo.PackageFoodItems AS pfi
                    INNER JOIN dbo.FoodItems AS i ON i.ItemID=pfi.ItemID
                    WHERE pfi.PackageID=dbo.Packages.PackageID
                    ORDER BY i.ItemName FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, N''), N'Menu details available on request') AS IncludedItems,
                MinGuests, MaxGuests FROM dbo.Packages WHERE IsActive=1 ORDER BY PackageName, PackageID;";
            try
            {
                using (SqlConnection connection = new SqlConnection(ConfigurationManager.ConnectionStrings["CateringDb"].ConnectionString))
                using (SqlDataAdapter adapter = new SqlDataAdapter(sql, connection))
                {
                    DataTable packages = new DataTable();
                    adapter.Fill(packages);
                    rptPackages.DataSource = packages;
                    rptPackages.DataBind();
                    if (packages.Rows.Count == 0)
                    {
                        lblPackageMessage.Text = "No active packages are available yet.";
                    }
                }
            }
            catch (SqlException)
            {
                lblPackageMessage.Text = "Packages are unavailable. Check that the database is running and set up.";
            }
            catch (InvalidOperationException)
            {
                lblPackageMessage.Text = "Package storage is not configured.";
            }
        }
    }
}
