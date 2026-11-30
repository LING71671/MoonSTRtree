///|
#export_name("build_index_3d")
pub fn build_index_3d(
  coordinates : FixedArray[Double],
  capacity : Int32,
) -> @tree.StrTree3D {
  guard coordinates.length() % 6 == 0 else {
    abort("Expected six coordinates per box")
  }
  let items = Array::makei(coordinates.length() / 6, fn(i) {
    let p = i * 6
    (
      @geometry.Box3D::new(
        coordinates[p],
        coordinates[p + 1],
        coordinates[p + 2],
        coordinates[p + 3],
        coordinates[p + 4],
        coordinates[p + 5],
      ),
      i,
    )
  })
  @tree.StrTree3D::build(items, node_capacity=capacity)
}

///|
#export_name("query_range_3d")
pub fn query_range_3d(
  tree : @tree.StrTree3D,
  x1 : Double,
  y1 : Double,
  z1 : Double,
  x2 : Double,
  y2 : Double,
  z2 : Double,
) -> FixedArray[Int32] {
  host_array(tree.query(@geometry.Box3D::new(x1, y1, z1, x2, y2, z2)))
}

///|
#export_name("query_point_3d")
pub fn query_point_3d(
  tree : @tree.StrTree3D,
  x : Double,
  y : Double,
  z : Double,
) -> FixedArray[Int32] {
  host_array(tree.query_point(x, y, z))
}

///|
#export_name("query_knn_3d")
pub fn query_knn_3d(
  tree : @tree.StrTree3D,
  x : Double,
  y : Double,
  z : Double,
  k : Int32,
) -> FixedArray[Int32] {
  host_array(tree.query_knn(x, y, z, k))
}

///|
#export_name("query_sphere")
pub fn query_sphere(
  tree : @tree.StrTree3D,
  x : Double,
  y : Double,
  z : Double,
  radius : Double,
) -> FixedArray[Int32] {
  host_array(tree.query_sphere(x, y, z, radius))
}

///|
#export_name("query_segment_3d")
pub fn query_segment_3d(
  tree : @tree.StrTree3D,
  x1 : Double,
  y1 : Double,
  z1 : Double,
  x2 : Double,
  y2 : Double,
  z2 : Double,
) -> FixedArray[Int32] {
  host_array(tree.query_segment(x1, y1, z1, x2, y2, z2))
}

///|
#export_name("index_stats_3d")
pub fn index_stats_3d(tree : @tree.StrTree3D) -> FixedArray[Double] {
  let stats = tree.stats()
  [
    stats.num_items.to_double(),
    stats.num_nodes.to_double(),
    stats.height.to_double(),
    stats.fill_factor,
    stats.estimated_memory_bytes.to_double(),
  ]
}

///|
/// Internal volumes are [minX,minY,minZ,maxX,maxY,maxZ,depth].
#export_name("index_boxes_3d")
pub fn index_boxes_3d(tree : @tree.StrTree3D) -> FixedArray[Double] {
  let boxes : Array[Double] = []
  if tree.num_items() == 0 {
    return host_array(boxes)
  }
  let stack : Array[(Int32, Int32)] = [(tree.root_index(), 0)]
  while stack.pop() is Some((node, depth)) {
    if tree.is_leaf_at(node) {
      continue
    }
    let box = tree.node_bounds_at(node)
    boxes.push(box.min_x)
    boxes.push(box.min_y)
    boxes.push(box.min_z)
    boxes.push(box.max_x)
    boxes.push(box.max_y)
    boxes.push(box.max_z)
    boxes.push(depth.to_double())
    for i = 0; i < tree.child_count_at(node); i = i + 1 {
      stack.push((tree.child_index_at(node, i), depth + 1))
    }
  }
  host_array(boxes)
}
