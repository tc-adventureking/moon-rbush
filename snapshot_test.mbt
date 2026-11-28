///|
test "a bad second rectangle leaves the destination usable for a later restore" {
  let old = @rbush.BBox::new(10, 10, 12, 12)
  let destination = @rbush.RBush::new((b : @rbush.BBox) => b)
  destination.insert(old)
  let first = @rbush.BBox::new(0, 0, 1, 1)
  let second = @rbush.BBox::new(2, 2, 3, 3)
  let source = @rbush.RBush::new((b : @rbush.BBox) => b)
  source.insert(first)
  source.insert(second)
  let malformed = source.to_json(b => {
    if b == second {
      Json::null()
    } else {
      b.to_json()
    }
  })
  let mut decoded = 0
  let rejected = try {
    destination.restore(malformed, j => {
      let box = @rbush.BBox::from_json(j)
      decoded += 1
      box
    })
    false
  } catch {
    @rbush.InvalidBBox => true
    _ => false
  }
  assert_true(rejected)
  assert_eq(decoded, 1)
  assert_eq(destination.all(), [old])
  destination.restore(source.to_json(b => b.to_json()), j => {
    @rbush.BBox::from_json(j)
  })
  assert_false(destination.collides(old))
  assert_true(destination.remove(first))
  assert_eq(destination.search(second), [second])
}
