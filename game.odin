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
  ball_vel := rl.Vector2 { 0, 100 }
  ball_radius := f32(16)

  for !rl.WindowShouldClose() {
    rl.BeginDrawing()
    rl.ClearBackground({110, 184, 168, 255})

    if rl.IsKeyDown(.LEFT) || rl.IsKeyDown(.C) {
      player_vel.x = -300
    } else if rl.IsKeyDown(.RIGHT) || rl.IsKeyDown(.V) {
      player_vel.x = 300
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
