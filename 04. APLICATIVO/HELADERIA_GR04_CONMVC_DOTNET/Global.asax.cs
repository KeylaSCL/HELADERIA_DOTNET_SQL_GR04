using System.Web.Mvc;
using System.Web.Routing;

namespace Heladeria
{
    public class MvcApplication : System.Web.HttpApplication
    {
        protected void Application_Start()
        {
            GlobalFilters.Filters.Add(new HandleErrorAttribute());
            GlobalFilters.Filters.Add(new Utilidades.TokenEnPostAttribute());
            RouteConfig.RegisterRoutes(RouteTable.Routes);
        }
    }
}
