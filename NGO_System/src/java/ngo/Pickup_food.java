package ngo;

/**
 * Food pickups. See {@link PickupServlet}.
 *
 * @author Onkar
 */
public class Pickup_food extends PickupServlet {

    @Override
    protected String table() {
        return "pickup_food";
    }

    @Override
    protected String formPage() {
        return "pickup_food.jsp";
    }

    @Override
    protected String adminPage() {
        return "Admin_Pickupfood.view.jsp";
    }
}
