package milestone1;

import java.util.ArrayList;
import milestone2.Visitor;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Composite of the Composite: a group of spaces and/or other partitions (a floor, the basement,
// the whole building). Users are given areas that can be partitions, so permissions and area
// requests act on all the spaces below.
public class Partition extends Area {
  // spaces and/or other partitions
  private final ArrayList<Area> children;
  private static final Logger logger = LoggerFactory.getLogger(Partition.class);

  public Partition(String id) {
    super(id);
    this.children = new ArrayList<>();
  }

  public void addChild(Area child) {
    children.add(child);
  }

  // pre-order: the partition itself first, then its children
  @Override
  public void accept(Visitor visitor) {
    logger.debug("Visiting partition {} with {} children", id, children.size());
    visitor.visitPartition(this);

    for (Area child : children) {
      child.accept(visitor);
    }
  }

  public JSONObject toJson(int depth) {
    // for depth=1 only the root and children,
    // for recusive = all levels use Integer.MAX_VALUE
    JSONObject json = new JSONObject();
    json.put("class", "partition");
    json.put("id", id);
    json.put("doors_state", getDoorsState());
    JSONArray jsonAreas = new JSONArray();
    if (depth > 0) {
      for (Area a : children) {
        jsonAreas.put(a.toJson(depth - 1));
      }
      json.put("areas", jsonAreas);
    }
    return json;
  }

}