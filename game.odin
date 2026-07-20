package game 

import rl "vendor:raylib"
import fmt "core:fmt"

BlockMeta :: struct {
  source: rl.Rectangle,
  dest: rl.Rectangle,
}
// try creating a tilemap and having that be the source data
// [][]bool basically
// or [][]*BlockMeta including rl.Rectangle entries?
// would store all coordinates redundantly though
// maybe blockmeta only needs the color? null check would determine if its occupied

// thinking in terms of data
// examples; 
// -- avoid hashmap 
// -- avoid allocating unused memory
//   -- avoid large gaps in memory
//   -- this would be a place where custom allocators could be handy

Collision :: struct {
  collided: bool,
  collision_point: rl.Vector2,
}

main :: proc() {
  // rl.SetConfigFlags({.WINDOW_RESIZABLE})
  win_width :: 1280
  win_height :: 720
  rl.InitWindow(win_width, win_height, "Brick Breaker")
  defer rl.CloseWindow()

  floor := f32(win_height - 64)
  player_pos := rl.Vector2 { 640,floor }
  player_vel: rl.Vector2 // might not need the Y just keeping it as an option
  player_hitbox := rl.Vector2 { 96,16 }

  ball_pos := rl.Vector2 { win_width/2, win_height/2 }
  ball_vel := rl.Vector2 { 0, 400 }
  ball_radius := f32(16)

  for !rl.WindowShouldClose() {
    rl.BeginDrawing()
    rl.ClearBackground({110, 184, 168, 255})

    if rl.IsKeyDown(.LEFT) || rl.IsKeyDown(.C) {
      player_vel.x = -400
    } else if rl.IsKeyDown(.RIGHT) || rl.IsKeyDown(.V) {
      player_vel.x = 400
    } else {
      player_vel.x = 0
    }

    player_pos.x = calc_pos(player_pos.x, player_vel.x, 0, player_hitbox.x, f32(win_width))

    ball_pos.x = calc_pos(ball_pos.x, ball_vel.x, -ball_radius, ball_radius, f32(win_width))
    ball_pos.y = calc_pos(ball_pos.y, ball_vel.y, -ball_radius, ball_radius, f32(win_height))

    rl.DrawRectangleV(player_pos, player_hitbox, rl.BLACK)
    rl.DrawCircleV(ball_pos, ball_radius, rl.RED)

    rl.EndDrawing()
  }
}

/* calculates position for 1 axis */
calc_pos :: proc(pos: f32, vel: f32, hitbox_min: f32, hitbox_max: f32, win_max: f32) -> f32 {
  res := pos + (vel * rl.GetFrameTime())

  if res - hitbox_min < 0 { res = hitbox_min }

  if res + hitbox_max > win_max { res = win_max - hitbox_max }

  return res
}

/* checks collision between a circle and a rectangle 
 * circle_loc assumed to be circle center
 * rect_loc assumed to be top left of rectangle
 * returns collision point to normalize against
 */
get_collision :: proc(circle_loc: rl.Vector2, circle_radius: f32, rect_loc: rl.Vector2, rect_box: rl.Vector2) -> Collision {
  result: Collision

  // calculate closest x and closest y within rectangle to circle center
  rx := min(rect_loc.x + rect_box.x, max(circle_loc.x, rect_loc.x))
  ry := min(rect_loc.y + rect_box.y, max(circle_loc.y, rect_loc.y))

  // check if that is inside the circle
  dx := circle_loc.x - rx
  dy := circle_loc.y - ry

  // compare squared distance to avoid square root calc
  di_sq := (dx * dx) + (dy * dy) 
  collides := di_sq < circle_radius * circle_radius
  if !collides { return result }

  result.collided = true
  result.collision_point = rl.Vector2 {rx,ry}
  return result
}

/* returns position adjustment required for circle collision 
 * TODO revisit this.. we need to use sliding collision detection instead
 */
norm_collision_circle :: proc(circle_loc: rl.Vector2, circle_radius: f32, collision: Collision) -> rl.Vector2 {
  
}

max :: proc(val1, val2: f32) -> f32 {
  if val1 > val2 { 
    return val1 
  } else {
    return val2
  }
}
min :: proc(val1, val2: f32) -> f32 {
  if val1 < val2 { 
    return val1 
  } else {
    return val2
  }
}
