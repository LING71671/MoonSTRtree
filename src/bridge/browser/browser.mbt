///|
/// Browser host boundary. JavaScript passes coordinates; MoonBit owns the index.
#export_name("build_index")
pub fn build_index(
  coordinates : FixedArray[Double],
  capacity : Int32,
) -> @tree.StrTree {
  @tree.StrTree::build_coordinates(
    Array::from_fixed_array(coordinates),
    node_capacity=capacity,
  )
}

///|
#export_name("query_range")
pub fn query_range(
  tree : @tree.StrTree,
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
) -> FixedArray[Int32] {
  host_array(tree.query(@geometry.Rect::new(x1, y1, x2, y2)))
}

///|
#export_name("query_point")
pub fn query_point(
  tree : @tree.StrTree,
  x : Double,
  y : Double,
) -> FixedArray[Int32] {
  host_array(tree.query_point(x, y))
}

///|
#export_name("query_knn")
pub fn query_knn(
  tree : @tree.StrTree,
  x : Double,
  y : Double,
  k : Int32,
) -> FixedArray[Int32] {
  host_array(tree.query_knn(x, y, k))
}

///|
#export_name("query_segment")
pub fn query_segment(
  tree : @tree.StrTree,
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
) -> FixedArray[Int32] {
  host_array(tree.query_segment(x1, y1, x2, y2))
}

///|
#export_name("query_circle")
pub fn query_circle(
  tree : @tree.StrTree,
  x : Double,
  y : Double,
  radius : Double,
) -> FixedArray[Int32] {
  host_array(tree.query_circle(x, y, radius))
}

///|
/// Numeric payload estimates exclude runtime overhead and temporary allocations.
#export_name("index_stats")
pub fn index_stats(tree : @tree.StrTree) -> FixedArray[Double] {
  let nodes = tree.num_nodes()
  let mut branches = 0
  for i = 0; i < nodes; i = i + 1 {
    if !tree.is_leaf_at(i) {
      branches = branches + 1
    }
  }
  let edges = tree.total_edges()
  let fill = if branches == 0 {
    1.0
  } else {
    edges.to_double() /
    (branches.to_double() * tree.node_capacity().to_double())
  }
  [
    tree.num_items().to_double(),
    nodes.to_double(),
    tree.height().to_double(),
    fill,
    (nodes * 44 + edges * 4).to_double(),
  ]
}

///|
/// Each internal MBR is encoded as [minX, minY, maxX, maxY, depth].
#export_name("index_boxes")
pub fn index_boxes(tree : @tree.StrTree) -> FixedArray[Double] {
  let boxes : Array[Double] = []
  if tree.num_items() == 0 {
    return host_array(boxes)
  }
  let stack : Array[(Int32, Int32)] = [(tree.root_index(), 0)]
  while stack.pop() is Some((node, depth)) {
    if tree.is_leaf_at(node) {
      continue
    }
    let rect = tree.node_bounds_at(node)
    boxes.push(rect.min_x)
    boxes.push(rect.min_y)
    boxes.push(rect.max_x)
    boxes.push(rect.max_y)
    boxes.push(depth.to_double())
    for i = 0; i < tree.child_count_at(node); i = i + 1 {
      stack.push((tree.child_index_at(node, i), depth + 1))
    }
  }
  host_array(boxes)
}
