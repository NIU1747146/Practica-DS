package milestone1;

import milestone1.doorstates.States;
import milestone2.DoorsGivingAccessVisitor;
import milestone2.Visitor;
import org.json.JSONObject;

// Node of the tree that models the building (Composite pattern): Space is a leaf and Partition
// groups spaces and other partitions, so requests and user groups treat both the same way. The
// traversals of the tree are not here but in the visitors (Visitor pattern); accept() is the
// only entry point.
public abstract class Area {
  protected final String id;

  protected Area(String id) {
    this.id = id;
  }

  public String getId() {
    return id;
  }

  public abstract void accept(Visitor visitor);

  public abstract JSONObject toJson(int depth);

  // Says if all the doors giving access to this area are locked ("locked"), all unlocked
  // ("unlocked") or some of each ("mixed"). It is sent in the JSON so the Flutter app can show
  // it without asking for every door. The doors are found with the same visitor as RequestArea.
  public String getDoorsState() {
    DoorsGivingAccessVisitor visitor = new DoorsGivingAccessVisitor();
    accept(visitor);

    int locked = 0;
    int unlocked = 0;
    for (Door door : visitor.getDoors()) {
      if (door.getStateName().equals(States.LOCKED)) {
        locked++;
      } else if (door.getStateName().equals(States.UNLOCKED)) {
        unlocked++;
      }
    }

    int total = visitor.getDoors().size();
    if (total == 0) {
      return "none";
    } else if (locked == total) {
      return "locked";
    } else if (unlocked == total) {
      return "unlocked";
    } else {
      return "mixed";
    }
  }
}
