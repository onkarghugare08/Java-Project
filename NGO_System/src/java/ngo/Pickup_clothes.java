package ngo;

/**
 * Clothes pickups. See {@link PickupServlet}.
 *
 * @author Onkar
 */
public class Pickup_clothes extends PickupServlet {

    @Override
    protected String table() {
        return "pickup_clothes";
    }

    @Override
    protected String formPage() {
        return "clothes_pickup.jsp";
    }

    @Override
    protected String adminPage() {
        return "Admin_Pickupclothes.view.jsp";
    }
}
