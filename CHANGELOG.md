# Changelog

## Unreleased

### Added

- Support Julia 1.14, also the optimized build, the juliaup channel `1.14+opt`: `Manifest-v1.14.toml.default` is its default manifest, and CI tests it on Ubuntu, with its release candidate until 1.14.0 is out.

### Changed

- `bin/install -i` also offers the installed channels `<version>+opt`, and installs only a released Julia version if none is there.
- `bin/update_default_manifests` uses the channel `<version>+opt` of a Julia version if only that one is installed.

## KiteUtils v0.15.0 2026-12-28

### Changed

- BREAKING: the heading and the course turn right-handed about the outward radial, from the ground station through the kite, like the azimuths turn about up: a nose or velocity to the right as seen from the ground station is `+π/2`, where it was `-π/2`. Zero still points to zenith. `calc_heading(attitude, elevation, azimuth; respos=true)` and `calc_course(velocityENU, elevation, azimuth; respos=true)` take `azimuth_east` and no wind direction; `upwind_dir`, and `calc_course`'s positional `upwind_dir` and `respos`, are gone. For the default wind from the west the old wind-frame azimuth is the same number, so such a call only changes sign.
- BREAKING: the Small Earth frame is right-handed with z along the outward radial: x up the sphere, y to the right as seen from the ground station. `fromENU2SE`, the new name of `fromW2SE`, returns the y and z components with the opposite sign.
- `fromW2SE` is renamed to `fromENU2SE`, because it takes an ENU vector and `azimuth_east`. The old name is deprecated and still works.
- `load_log` does not convert the heading and the course of older logs: in a log of a flight simulated with KiteModels they keep the old sign, so they look mirrored next to a new one. The version of KiteUtils that wrote an `.arrow` log is `load_log(name).metadata["kiteutils_version"]`; it is missing in logs written before v0.13. They are not converted automatically, because not every package that writes logs used the old sign.
- The functions for modifying yaml files, `readfile`, `writefile`, `change_value`, `update_yaml_scalar`, `insert_yaml_scalar_in_section`, `get_comment` and `get_unit`, are declared `public`; they were documented, but not part of the public API.

### Removed

- BREAKING: `calc_heading_w` and `fromEG2W`, the nose vector in the wind frame and the rotation from the ground-station to the wind frame. Nothing in the package used them any more: the heading and the course do not depend on the wind direction.

### Fixed

- `change_value` replaces the whole value of a line with a multibyte character, e.g. `°` or `ü`, and no comment; it kept the end of the old value, because it took the number of characters as the last index. A new value with a multibyte character no longer fails with a `StringIndexError`.

## KiteUtils v0.14.2 2026-11-08

### Fixed

- `load_log` reads a log with no winch back as one with no winch; it took every such log for one winch, and reading a row then threw a `DimensionMismatch`.

## KiteUtils v0.14.1 2026-11-01

### Added

- `SysState` columns for the outputs of a run: `force_x/y/z`, `wind_x/y/z` and `acc_x/y/z` per point, `turn_acc_x/y/z` per wing then body, and `winch_acc` and `winch_friction` per winch. A log written before they existed reads them as zeros.

### Changed

- `elevation`, `azimuth`, `heading`, `course` and `AoA` are stored per wing, in the `SysState` fields `elevations`, `azimuths`, `headings`, `courses` and `AoAs`. The old names remain properties: on a `SysState` they read and write wing 1, on a `SysLog`'s `syslog` they read and write wing 1's time series, and an older log loads them into wing 1.

## KiteUtils v0.14.0 2026-10-22

### Changed

- BREAKING: `azimuth_east` turns anti-clockwise seen from above, `atan(y, x)`, like `azimuth_north` and the wind-frame azimuth; it turned clockwise before. Code that used `-azimuth_east(vec)` as the right-handed angle now uses `azimuth_east(vec)`.

### Fixed

- The docstring of `azn2azw` says the wind-frame azimuth turns anti-clockwise, as it does; it said clockwise.

## KiteUtils v0.13.3 2026-10-21

### Added

- `set_output_path(output_path="")` and `get_output_path()`, the folder `save_log`,
  `load_log`, `export_log` and `import_log` use when no `path` is passed: the data
  folder until `set_output_path` names another, which `get_output_path` creates when it
  is missing.
- `path`, a keyword of `import_log`, as `load_log` already has.
- The example menu offers `test_heading` and `test_heading_II`.

### Changed

- The examples plot with MakieControlPlots instead of ControlPlots, so they no longer
  need Python and Matplotlib, and `install_examples` adds MakieControlPlots.
- Widen the compat bounds to allow CSV 1, DocStringExtensions 0.10,
  OrderedCollections 2 and Parsers 3.

### Fixed

- `import_log` reads vectors written with a Float32 exponent (`1.7f-5`), which
  Parsers 3 no longer accepts by itself.

## KiteUtils v0.13.2 2026-10-11

### Fixed

- `demo_state` stores an attitude aligned with the tether, as its docstring says and as
  `demo_state_4p` does: up along the last tether segment, the right wing horizontal and
  normal to the plane of the tether, aft downwind. Since 0.13.0 it stored
  `fromKS2KA(RotXYZ(pi/2, -pi/2, 0))`, but that quaternion was a viewer quaternion
  (KiteViewers drew it with `ned=false`), not a `KS` attitude, so viewers that convert
  the `KA` attitude drew the demo kite turned by 90°.

## KiteUtils v0.13.1 2026-09-26

### Added

- `sys_log(logger, name="sim_log"; colmeta, metadata)` is exported. It builds the
  `SysLog` of a `Logger` in memory, so reading a log back no longer has to go through
  a file.
- `default_colmeta()` is the per-column metadata `save_log`, `demo_log` and
  `import_log` attach to a log, exported so a caller can start from it to name a
  column of its own.
- `metadata`, a keyword of both `save_log` methods and of `sys_log`, taking a
  `Dict{String, String}` that is written as the table metadata of the .arrow file and
  read back into the new `SysLog.metadata` field by `load_log`. It is opaque to
  KiteUtils, so a caller can attach a document of its own to a log; the keys
  `log_metadata` writes are merged over it, so a log always declares its own frame
  convention.
- `Logger.created`, the date and time the logger was constructed, as an ISO 8601 string
  in local time. Every log saved from a logger carries it as the `created` table
  metadata key; a `created` of the caller's own in `metadata` wins.
- A wing count `K` and a panel count `N`, type parameters of
  `SysState{P, O, K, D, L, W, T, S, N, F}` and `Logger{P, O, K, D, L, W, T, S, N, F, Q}`.
  Of the O oriented frames the first K are wings and the rest bodies, and the last O
  position slots hold them in that order; `SysState{P, O, K, ...}()` asserts `K <= O`.
- `wings` and `bodies`, keywords of `SysState(P; ...)` and `Logger(P, steps; ...)`:
  `wings=2, bodies=1` for two wings and a rigid body. `orients=O` stays, as one wing
  and `O - 1` bodies.
- `wing_Q`, `body_Q`, `wing_pos` and `body_pos` address one wing or body by those
  offsets, as a mutable view of a `SysState` or a time series of a log's `syslog`.
- `gamma_distribution`, one circulation per aerodynamic panel, sized by `N` and by the
  `panels` keyword of both constructors: `SysState(P; ..., panels)` and
  `Logger(P, steps; ..., panels)`.
- `set_ext_force_x`, `set_ext_force_y` and `set_ext_force_z`, the external force
  applied to each point, ENU. It was settable but unlogged, so a run driven by one
  could not be replayed from its log.
- `fromKS2KA_body_columns!(x, y, z)` converts a log's per-body component columns in
  place, as `fromKS2KA_columns!` does its quaternion columns.

### Changed

- The two aerodynamic loads are stored one field per component, each holding one entry
  per wing, so a system with a second wing can log both:
  `aero_force_KA_x`/`aero_force_KA_y`/`aero_force_KA_z` and
  `aero_moment_KA_x`/`aero_moment_KA_y`/`aero_moment_KA_z`; wing `k`'s force along x is
  `aero_force_KA_x[k]`. `aero_force_KA` and `aero_moment_KA` are properties holding wing
  1's 3-vector, read and written as before on a `SysState` and read per step on a log.
  `load_log` and `import_log` read a pre-split log's 3-vector back as wing 1, under that
  name or the `aero_force_b` it carried before v0.13.0, and convert the component columns
  of a `KS` log as they already convert `turn_rate_x`/`_y`/`_z`.
- `syslog(logger)` and `sys_log(logger, ...)` return the steps that were logged,
  not every step the logger has room for. A `Logger(P, steps)` that logged fewer
  than `steps` states no longer yields a log padded with zero rows.
- `save_log(logger, ...)` leaves the logger alone. It used to resize every column
  of the logger down to the number of logged steps, which ended the logger's
  preallocation and silently dropped everything logged afterwards.
- `demo_syslog(P, O, D, L, W, T, S, N; wings)` returns states of those counts; it threw
  a `DimensionMismatch` for any count but `P`. `demo_state(P; counts...)` takes the
  keywords of `SysState(P; ...)` for the same purpose.
### Fixed
- `save_log(load_log(name))` threw a `BoundsError` out of Arrow. `load_log` filled
  `SysLog.colmeta` with bare `String` values where every other producer fills it with
  `["name" => value]`, the shape `Arrow.write(; colmetadata=...)` iterates as pairs.
  `load_log` now builds that shape, and the field is typed
  `Dict{Symbol, Vector{Pair{String, String}}}` so the other one cannot get in.

## KiteUtils v0.13.0 2026-09-14
### Added
- `FrameConvention`, an enum with the two body-frame conventions used in the
  OpenSourceAWE packages: `KA` (aft-right-up, reported against ENU) and `KS`
  (forward-right-down, reported against NED).
- `fromKS2KA` and `fromKA2KS` convert an orientation between the two conventions. An
  orientation is a body-to-world rotation, so it is rotated on both sides; a world
  vector is not an orientation and takes `fromENU2NED` or `fromNED2ENU`, which rotate on
  one. `fromKS2KA_columns!` converts a log's quaternion columns in place.
- `euler_KS` reports roll, pitch and yaw from a `KA` attitude, and `orient_matrix`
  accepts an attitude in any form.
- `fromKS2KA_body` and `fromKA2KS_body` convert a vector resolved in the body frame —
  a force, a moment, a turn rate — between the two conventions. Only the body frame
  turns for one of those, where an orientation turns both and a world vector turns the
  world frame: three kinds of quantity, three rules, and no type catches the wrong one.
- `.arrow` logs carry table-level metadata naming the frame convention and the
  KiteUtils version that wrote them (`log_metadata`); `log_convention` reads it
  back. Nothing was stored there before, so its absence identifies an older log.
### Changed
- BREAKING: quaternions in `SysState` are `KA`, and it holds no other convention.
- BREAKING: `aero_force_b` and `aero_moment_b` are renamed `aero_force_KA` and
  `aero_moment_KA`. The `b` named no frame — the field documented itself as the "KB
  reference frame", which nothing defines — and the components are `KA`, so the name
  now says which. `load_log` still reads the old column name.
- BREAKING: `SysState` drops `tether_induced_force` and `tether_induced_moment`.
  Nothing filled them: both models copy a rigid body's `tether_force`/`tether_moment`
  into the state and neither updates those during a step, so every logged column was
  constant. The net tether load on a body is the sum of the `spring_force` entries of
  the segments attached to it. `load_log` ignores the two columns in an older log.
- BREAKING: `SysState` drops `roll`, `pitch` and `yaw`. They were the same
  orientation in another form, and keeping them meant keeping a second convention
  in the state: measured against NED, because that is what the Xsens IMU and flight
  test data use, whereas everything else is ENU. Reporting them in `KA` instead was
  the alternative and is worse — the axis names stop matching the axes, so roll
  changes sign and yaw is offset a quarter turn and runs backwards, which reads as
  a model error next to a measured trace. Call `euler_KS(ss.orient)` instead.
- Logs carry their frame convention, so `load_log` converts what it reads into
  `KA` — the orientations and every body-resolved column alike, `turn_rates`,
  `aero_force_KA`, `aero_moment_KA` and `turn_rate_x`/`_y`/`_z`, so the state that
  comes out of a load never mixes the two. Only logs from 0.13 onwards declare a
  convention; an older log is `KS`, that being what the format specified, and is
  converted with a warning saying so. `load_log(name; frame=KA)` is the escape hatch
  for a log that did not honour the specification, SymbolicAWEModels having written
  `KA` into the field unconverted. A log declaring a convention this version does not
  know is refused rather than guessed at.
- `import_log` reads every column `export_log` writes, rather than the two dozen it
  named, so a .csv round-trips a whole `SysState` and a .csv holding `KS` has its body
  columns converted like an .arrow's. It takes the same `frame` keyword, a .csv
  carrying no metadata and not being datable; that defaults to `KA`, which is what
  `export_log` writes from a loaded log.
- BREAKING: `calc_heading`, `calc_heading_w` and `quat2viewer`
  take an attitude in the `KA` convention, as a quaternion or rotation matrix. A
  `KS` orientation is converted by the caller: `quat2viewer(fromKS2KA(q))`. Roll, pitch
  and yaw passed as a 3-element vector still work and are still `KS`, so existing
  call sites keep their result.
- BREAKING: `calc_clock_angle` is removed. It returned the same angle as
  `calc_heading` for every attitude and kite position, projecting the nose onto the
  same plane against the same reference, and threw near zenith where `calc_heading`
  does not.
- `demo_state_4p` stored a viewer-frame quaternion rather than the documented
  one; both demo states now store `KA`.
- `fromKS2EX` and `fromEX2EG` are sensor ingest only. Nothing downstream of the
  sensor uses them: the heading is computed in ENU from the `KA` attitude, which
  `test-frames.jl` shows equals the old chain exactly over a sweep of attitudes
  and kite positions.
- BREAKING: `enu2ned` and `ned2enu` are renamed `fromENU2NED` and `fromNED2ENU`,
  matching the `fromX2Y` naming the other frame transformations already use.
- `euler2rot` returns an `SMatrix`, and `fromNED2ENU` calls `fromENU2NED`, the two being
  the same involution.
- BREAKING: assigning the wind representation that `use_wind_vec` makes the derived
  one now throws an `ArgumentError` instead of being discarded by `sync_wind!` on the
  same line. That is `set.wind_vec` while `use_wind_vec` is `false`, and `set.v_wind`,
  `set.upwind_dir` or `set.upwind_elevation` while it is `true`. Reading either
  representation is unchanged, and so is loading a `.yaml` that carries both.

## KiteUtils v0.12.2
### Added
- the loads a step produces, so a log can be replayed with force vectors drawn:
  `aero_force_x`/`aero_force_y`/`aero_force_z` and
  `drag_force_x`/`drag_force_y`/`drag_force_z`, one entry per point in the ENU
  reference frame, and `spring_force`, one per segment.
- type parameter `S` (segments), with `segments` a keyword of both constructors:
  `SysState(P; ..., segments)` and `Logger(P, steps; ..., segments)`.
### Changed
- `SysState` is now `SysState{P, O, D, L, W, T, S, F}` and `Logger` is
  `Logger{P, O, D, L, W, T, S, F, Q}`; both constructors take the count as the
  `segments` keyword, so nothing that builds them the documented way changes.
- `load_log` reads the new columns when a log carries them and zero-fills them
  when it does not, so logs written before this release still load.

## KiteUtils v0.12.1 14-08-2026
### Changed
- widen the `Parameters` compat bound to `"0.12.3, 0.13"`; the only macros used
  (`@with_kw`, `@with_kw_noshow`, `@deftype`, on `Settings`, `Logger` and
  `SysState`) are unaffected between 0.12.3 and 0.13.1, verified by running the
  full test suite (1100+ tests) against 0.13.1

## KiteUtils v0.12.0 12-08-2026
### Breaking
- `Logger` takes one positional count and keywords for the rest:
  `Logger(P, steps; orients, deflections, pulleys, winches, tethers, precision)`.
  The three positional methods `Logger(P, steps)`, `Logger(P, O, steps)` and
  `Logger(P, O, D, steps)` are gone.
- `Logger` is now `Logger{P, O, D, L, W, T, F, Q}`. The fourth parameter used to
  be the step count and is now the pulley count, so a written-out
  `Logger{P, O, D, steps}` no longer means what it did; it is an incomplete type
  and constructing it raises a `MethodError`.
- `SysState` is now `SysState{P, O, D, L, W, T, F}`. A six-parameter spelling
  used to end in the float type and now ends in the tether count, so
  `SysState{P, O, D, L, W, Float64}` no longer means what it did.
- `SysState` is built the way `Logger` is:
  `SysState(P; orients, deflections, pulleys, winches, tethers, precision)`.
  The partial-type-parameter constructors `SysState{P}()` and `SysState{P, O}()`
  and their `args.../kwargs...` twins are gone; they now raise a `MethodError`.
  `SysState{P}` and friends still work as *types*, so annotations,
  `Vector{SysState{7}}` and `SysLog{P, O}` are unaffected; only construction
  moves. Set fields by assigning them after construction.
### Added
- `SysState` and `Logger` carry a complete differential state, so a single
  logged row is enough to restart a simulation: point velocities `VX`/`VY`/`VZ`,
  per-frame body turn rates `turn_rate_x`/`turn_rate_y`/`turn_rate_z`,
  per-twist_surface `twist_vel`, and pulley `pulley_len` and `pulley_vel` via
  the new type parameter `L`. `flap_angle` is a derived deflection and is not
  part of that state.
- type parameters `W` (winches), `T` (tethers) and `F` (float type). Passing
  `precision=Float64` logs a state that reproduces `integrator.u`; `MyFloat`
  (`Float32`) stays the default, so existing logs keep their size.
- `demo_syslog` takes the new counts as well:
  `demo_syslog(P, O=1, D=0, L=0, W=1, T=W; duration)`
### Fixed
- no field is fixed at four slots any more: `l_tether` follows the tether count,
  `v_reelout`/`winch_force`/`set_torque`/`set_speed`/`set_force` the winch count
  and `twist_angles` the twist_surface count
- `load_log` could return a `SysLog` whose rows could not be materialised:
  single-tether logs store `l_tether`, `v_reelout` and `winch_force` as scalars
  rather than one entry per winch, and those are now widened into slot 1
- columns absent from an older log were allocated with `undef` and left
  uninitialised, so they loaded as garbage rather than zero
### Changed
- `Qw`/`Qx`/`Qy`/`Qz` follow `F` instead of being fixed to `Float32`
- `load_log` derives `F` from the float type the file was written with instead
  of forcing `Float32`, so a `Float64` log stays `Float64`; the `pos` and
  `orients` views of a state and of a log follow that type too

## KiteUtils v0.11.13 07-08-2026
### Added
- `update_yaml_scalar` and `insert_yaml_scalar_in_section`, the comment-preserving
  yaml write helpers that were duplicated in `KiteModels.jl` and `V3Kite`. Unlike
  `change_value` they report whether the key was found, and can add a missing key
  to a section (or the section itself)

## KiteUtils v0.11.12 07-08-2026
### Added
- `heights`/`speeds` fields on the `environment` section of `Settings`, feeding
  the upcoming `CUSTOM_LOG`/`CUSTOM_EXP`/`CUSTOM_JET` wind profile laws
### Changed
- `profile_law` comments (in `settings.jl` and the shipped `data/*.yaml` files)
  now list all six profile laws instead of the stale four
### Fixed
- loading a settings file with a `profile_law` outside `0..6` now raises an
  `ArgumentError` instead of being silently accepted; fixed a related bug
  where a rejected load still left the global `PROJECT` marker pointing at
  the bad file, breaking the next `se()`/`update_settings()` call

## KiteUtils v0.11.11 04-08-2026
### Changed
- `bin/run_julia` no longer detects a running `Kaimon.jl` gate and no longer
  starts one; start kaimon yourself before launching the REPL
### Fixed
- `log_file` in the settings may be a bare filename again: parsing it threw a
  `BoundsError` unless it contained exactly one `/`, and silently truncated
  anything deeper (`out/logs/run` became `out/logs`)

## KiteUtils v0.11.10 03-08-2026
### Added
- add a `flap_angle` field to `SysState` (and `Logger`), one flap deflection δ
  per aero segment via the new type parameter `D`; `load_log` defaults it to
  zero for older logs

## KiteUtils v0.11.9 20-06-2026
### Added
- multi-frame orientations: `ss.orients[i]` (mutable per-frame quaternion view)
  and `ss.pos[i]` (mutable per-point position view) on `SysState`
- `.orient`/`.orients`/`.pos` accessors on `SysLog` and the underlying
  `StructArray`, returning per-timestep columns (e.g. `syslog.orients[frame][t]`)
### Changed
- store the `SysState` orientation as component-major arrays `Qw`/`Qx`/`Qy`/`Qz`
  (one entry per oriented frame), mirroring the `X`/`Y`/`Z` position layout;
  `SysState` gains a second type parameter `O` (number of oriented frames).
  Dispatch on `SysState{P}`, `isa SysState{P}`, construction via `SysState{P}()`
  (defaults `O=1`), and `.orient` access keep working unchanged
- `Logger` gains a type parameter `O`; `Logger(P, steps)` keeps one frame,
  `Logger(P, O, steps)` allocates `O` frames
- `load_log` reads both new (`Qw/Qx/Qy/Qz`) and legacy (`orient`) Arrow logs
- `show` still displays a single `orient` line (frame 1)

## KiteUtils v0.11.8 05-05-2026
### Added
- add `azimuth_rate` to `SysState`, including logging, display, and Arrow load/save support
- add functions `vsm_settings_file()`, `aero_geometry_file()`, and `structural_geometry_file()`
- add example `examples/load_extra_settings.jl` for loading extra settings files
- add the examples `examples/test_heading.jl` and `examples/test_heading_II.jl` to reproduce the heading gate
- add the page **Developer notes** to the documentation
- add support for `Kaimon.jl` to `run_julia`

### Changed
- update heading/azimuth transformation logic to reproduce heading gate reference results
- update related heading/reference-frame documentation and examples

### Fixed
- fix tests for the updated heading/transformation behavior

## KiteUtils v0.11.7 20-04-2026
### Added
- add version 4 of RecursiveArrayTools in compat

## KiteUtils v0.11.6 11-04-2026
### Added
- add `v_min` winch setting (minimum speed below which brake is active)
- add 3D wind representation with new settings fields:
  `upwind_elevation`, `wind_vec`, and `use_wind_vec`
- add `wind_vec_from_angles` and `angles_from_wind_vec` for converting
  between scalar wind parameters and ENU wind vectors
- add `sync_wind!` to keep scalar and vector wind representations in
  sync (called automatically when wind-related settings are modified)
- add `copy_examples` to the documentation
- add `AbstractKiteModel` and `KiteUtils` module docs to the
  documentation
### Changed
- rewrite reference frames documentation: clarify NED/ENU
  relationship, document `upwind_elevation`, improve formatting
- enable `checkdocs` in documentation build

## KiteUtils v0.11.5 04-03-2026
### Changed
- the `build_docu.jl` does no longer use the global environment
### Added
- add `LiveServer` to `docs/Project.toml`
- add `jetls` and `jetls_examples` to the bin folder for linting
- add `relax` argument to `Settings(project)` constructor
### Removed
- remove `initial` from required keys when `relax = false`

## KiteUtils v0.11.4 04-03-2026
### Added
- added fields `delta` and `stiffness_factor` to the `initial` section of `settings.yaml` and the `Settings` struct

## KiteUtils v0.11.3 04-03-2026
### Changed
- add field `dtmax` to the solver settings and the yaml files
- fixed warnings
### Fixed
- reading log files with a dot in the filename was not possible
### Added
- .JETLSConfig.toml.default
- .markdownlint.json

## KiteUtils v0.11.2 11-02-2026
### Changed
- updated StructArrays to latest version

## KiteUtils v0.11.1 31-01-2026
### Changed
- fixed all `JETLS.jl` warnings; remark: `JETLS.jl` requires Julia 1.12
- removed the second parameter from the function demo_syslog because it was not used
- all test sets can now be executed independently when using `JETLS.jl` and `https://github.com/aviatesk/TestRunner.jl`
  from within the editor
- applied `BestieTemplate.jl`; this added the files `Docs.yml`, `Test.yml`, `TestOnPRs.yml` and `ReusableTest.yml`.
  Removed the tests and the `docs` section from `CI.yml`. `CI.yml` is now only running `reuse-lint`.

## KiteUtils v0.11.0 26-08-2025
### Changed
- BREAKING: renamed c_spring to axial_stiffness and damping to axial_damping
### Added
- the fields tether_induced_force and tether_induced_moment

## KiteUtils v0.10.16 14-08-2025
### Fixed
- support subdirectories in data dir

## KiteUtils v0.10.15 10-07-2025
### Added
- added and exported the interface functions `init!`, `next_step!` and `update_sys_state`
### Fixed
- disabled warning "Key sim_settings not found..."

## KiteUtils v0.10.14 06-07-2025
### Added
- the functions `load_settings()` and `se()` have now a named param `relax`. If set to true, no section
  in the `settings.yaml` file is obligatory. This is useful for testing a package like `AtmosphericModels.jl`,
  where the `settings.yaml` does not need to have any other section than the section `environment`.
- the field `grid` was added to the `Settings` struct. It is defined as vector of Int64 values.
### Changed
- the section `winch` is no longer obligatory, even with `relax=false`

## KiteUtils v0.10.13 28-06-2025
### Added
- field `g_earth` to `Settings` and `settings_ram.yaml`
- abstract type `AbstractKiteModel`

## KiteUtils v0.10.12 23-06-2025
### Added
- field `kite_distances` (vector) to `Settings` and `settings.yaml`, section `initial`
- the first element of this vector can be accessed under the name `kite_distance`

## KiteUtils v0.10.11 18-06-2025
### Added
- added a Settings(project) constructor [#82](https://github.com/ufechner7/KiteUtils.jl/issues/84)

## KiteUtils v0.10.10 11-06-2025
### Changed
- changed fields to vector where needed for multiple wings
### Added
- added the depower and steering fields

## KiteUtils v0.10.9 10-06-2025
### Fixed
- assigning values to `set.l_tether` and `set.v_reel_out` is working again

## KiteUtils v0.10.8 09-06-2025
### Added
- implemented [#82](https://github.com/ufechner7/KiteUtils.jl/issues/82), new fields
  for Settings in the sections `initial` and `solver`

## KiteUtils v0.10.7 20-05-2025
### Fixed
- loading of old log files in arrow format with missing columns

## KiteUtils v0.10.6 13-05-2025
### Fixed
- fixed the log updates of the orientation by correctly initializing the logger

## KiteUtils v0.10.5 05-05-2025
### Fixed
- fixed the log updates of vectors by using dot assignments

## KiteUtils v0.10.4 04-05-2025
### Changed
- in the SysState struct, the fields `l_tether`, `v_reelout` and `force` are now vectors to allow logging the state of multiple tethers
### Added
- added the fields `side_slip`, `aero_force_b`, `aero_moment_b`, `twist_angles` and `turn_rates` to the SysState struct

## KiteUtils v0.10.3
### Fixed
- logging of the position vectors (actually, any vectors) should work again

## KiteUtils v0.10.2
### Added
- the section kps5 with the fields c_spring_kite, damping_kite_spring, rel_mass_p2, rel_mass_p3 and rel_mass_p4
### Fixed
- if one of the extra sections was missing, not all other extra sections were updated
- close #79, logging of vectors

## KiteUtils v0.10.1
### Added
- add the field `quasi_static` to the settings struct

## KiteUtils v0.10.0
### Changed
- update settings for the `KiteModels.jl` `RamAirKite` model
- make some sections of the settings non-obligatory
### Removed
- breaking: remove the outdated `3l` model settings
- breaking: remove the outdated `3l` initial state functions

## KiteUtils v0.9.7 - 2025-01-22
- add field `kcu_steering`

## KiteUtils v0.9.6 - 2024-12-19
### Added
- function `KiteUtils.install_examples()`
- add field `upwind_dir`, remove vector `v_wind_ref` from `Settings`and yaml files
- add the fields `max_acc`, `p_speed` and `i_speed` to `Settings`and yaml files

## KiteUtils v0.9.5 - 2024-12-06
### Changed
- add `bearing` to SysState for logging and plotting

## KiteUtils v0.9.4 - 2024-12-05
### Changed
- add set_steering, heading_rate, attractor to `SysState` for logging and plotting
### Fixed
- `build.jl`is now also working for two-element vectors

## KiteUtils v0.9.3 - 2024-11-20
### Changes
- downgrade min version of StructArrays to v0.6.18

## KiteUtils v0.9.2 - 2024-11-29
### Added
- add function calculate_rotational_inertia and example for using this function
- add the fields `set_torque`, `set_force`, `set_speed`, `alpha3`, `alpha4`, `roll`, `pitch`, `yaw`
  to `SysState` struct for logging and plotting

## KiteUtils v0.9.1 - 2024-11-15
### Changes
- add fig_8, cycle and acc to the SysState
- add smc, cmq and cord_length to Settings
### Fixed
- fix function menu()

## KiteUtils v0.9.0 - 2024-11-09
### Breaking changes
- you can (and should) now use `SysState{P}()` to create a new, empty SysState and then fill the fields with the actual values in other packages that use KiteUtils. This makes your code robust for later changes to the struct `SysState`.
### Changes
- all code related to logging of `SysState` structs is now auto-generated by the script `build.jl` based on the content
  of the file `sysstate.yaml`. This makes it much easier to add or remove fields for logging.
- the vectors v_wind_gnd, v_wind_200m and v_wind_kite were added to `SysState`
- the scalars AoA, CL and CD were added to SysState
- the properties `x`, `y` and `z` of `SysLog` now represent the position of the 4-point kite
### Added
- the properties `x1`, `y1` and `z1` of `SysLog` were added and represent the position of the 1-point kite

## KiteUtils v0.8.4 - 2024-10-31
- add `cms` to settings2.yaml, a steering dependant moment coefficient to represent the deformation based turning moment

## KiteUtils v0.8.3 - 2024-10-22
- add `cs_4p` to `settings2.yaml`, a correction factor for the steering sensitivity of the KPS4 model
- extend documentation of reference frames and the orientation

## KiteUtils v0.8.2 - 2024-10-18
### Changed
- the function calc_course expects now `upwind_dir` as parameter
- rename all parameters `up_wind_direction` to `upwind_dir`
- the function calc_heading expects now for the orientation the euler angles with respect to the NED reference frame
- it also expects the azimuth to be defined in wind reference frame
- the function fromW2SE expects now the azimuth to be defined in wind reference frame

## KiteUtils v0.8.1 - 2024-10-16
### Added
- function euler2rot
- function azn2azw (azimuth north to azimuth wind)
- function azimuth_north
### Removed
- removed function quat2frame because it was not well defined
- removed function calc_azimuth, replaced with more specific functions (see above)
### Changed
- renamed the parameter `yaw` to `azimuth_north` for `demo_state` and `demo_state_4p`
### Fixed
- fixed the function quat2viewer

## KiteUtils v0.8.0 - 2024-10-15
### Added
- add function calc_orient_rot
- add function quat2frame
- add function quat2viewer
- add is_right_handed_orthonormal
- add enu2ned
- add parameter `yaw` to the functions `demo_state` and `demo_state_4p`
### Fixed
- function quat2euler uses the function `dcm_to_angle` from `ReferenceFrameRotations.jl` now

## KiteUtils v0.7.12 - 2024-10-04
### Changed
- revert the change of the heading calculation in 7.11
- update the documentation on reference frames

## KiteUtils v0.7.11 - 2024-09-24
### Added
- the function `quat2euler(q)`, where `q` can be an `AbstractVector` or a `QuatRotation`. It returns roll, pitch and yaw in radian.
### Changed
- the function `calc_heading()` had the new parameter `upwind_dir` with the default `-pi/2`. Furthermore the result differs by `pi` from the old calculation. The old calculation was wrong.

## KiteUtils v0.7.10 - 2024-09-16
### Added
- the fields `foil_file`, `polar_file` and `flap_height` to the `Settings` struct
- the function `wrap2pi`
- the function `asin2`
- documentation for the yaml helper functions `readfile`, `writefile` and `change_value`

## KiteUtils v0.7.9 - 2024-09-05
### Added
- add function `import_log()` for importing of .csv files
### Changed
- update the documentation of reference frames

## KiteUtils v0.7.8 - 2024-08-22
### Fix
- add cd_kcu to the KCU parameter settings, second try

## KiteUtils v0.7.7 - 2024-08-14
### Changed
- add cd_kcu to the KCU parameter settings
- update system2.yaml and system_3l.yaml with the new settings
- the default parameter of the function `se()` is now PROJECT and not "system.yaml". This is a braking change.

## KiteUtils v0.7.6 - 2024-08-11
### Added
- unit tests for copy_settings()
- waiver regarding the copyright of TU Delft
- the files settings_3l.yaml and system_3l.yaml

## Changed
- copy_settings() now also copies the two new settings files

### Fixed
- improve CI.yml: code coverage works again, added cache

## KiteUtils v0.7.5 - 2024-08-09
### Added
- the fields kcu_model, kcu_diameter, depower_zero and degrees_per_percent_power
- the files system2.yaml and system2.yaml which use KCU2

### Fixed
- when calling se(); se("system2.yaml") the new settings where not used

## KiteUtils v0.7.4 - 2024-08-06
### Changed
- the first parameter of `demo_state_4p_3lines()` is now the number of middle tether particles

## KiteUtils v0.7.3 - 2024-08-05
### Added
- function `demo_state_4p_3lines()`
- `dependabot.yml` to the GitHub CI scripts, which keeps the GitHub actions up-to-date
### Changed
- added the `Base.@kwdef` decorator to the type SysState. This allows it to easily create
  a SysState struct from a JSON message

## KiteUtils v0.7.2 - 2024-07-24
### Changed
- renamed inertia_motor to inertia_total

## KiteUtils v0.7.1 - 2024-07-24
### Added
- new parameters `f_coulomb` and `c_vf` for the friction of the winch

## KiteUtils v0.7.0 - 2024-07-24
### Added
- new parameters `winch_model`, `drum_radius`, `gear_ratio`, `inertia_motor`
- print a warning if the section `kps4_3l` is missing

## KiteUtils v0.6.16 - 2024-06-25
### Changed
- new field `width_3l`
### Fixed
- read the fields for the KPS4-3L model from yaml file

## KiteUtils v0.6.15 - 2024-06-21
### Changed
- add fields needed for the new KPS4-3L model

## KiteUtils v0.6.14 - 2024-06-20
### Fixed
- all methods of the function save_log() accept now the named parameter `path`

## KiteUtils v0.6.13 - 2024-06-19
### Fixed
- downgraded RecursiveArrayTools because the latest version stopped working any longer

## KiteUtils v0.6.12 - 2024-06-18
### Changed
- add 6 more free variables, now 16 free variables can be logged per time step
- drop support for Julia 1.9

## KiteUtils v0.6.11 - 2024-04-22
### Changed
- the functions `export_log()` support now the named parameter `path` to specify the directory
### Fixed
- the function `load_log()` works now when a fully qualified filename is passed

## KiteUtils v0.6.10 - 2024-04-20
### Added
- new parameters `rel_compr_stiffness` and `rel_damping` in settings.yaml

### Changed
- the functions `load_log()` and `save_log()` have the new, optional, named parameter `path` to specify the file path;  if not specified, the default data path is used.

## KiteUtils v0.6.9 - 2024-04-16
### Added
- function fpc_settings()
- function fpp_settings()

## KiteUtils v0.6.8 - 2024-04-16
### Added
- function wc_settings(), which returns the name of the wc_settings.yaml file of the current project
### Changed
- the function load_settings(project) now expects the name of the `systems.yaml` file as parameter
- the key `project` in `systems.yaml` was replaced with the key `sim_settings`
- the key `wc_settings` was added to `systems.yaml`

## KiteUtils v0.6.6 - 2024-04-05
### Added
- add field `log_level` to `settings.yaml`and Settings struct

## KiteUtils v0.6.5 - 2024-04-03
### Added
- add field `solver` to `settings.yaml`and Settings struct

## KiteUtils v0.6.4 - 2024-03-29
### Changed
- the function `load_log()` does not require the number of tether segments as parameter any longer. It is derived from the content of the log file.

## KiteUtils v0.6.3 - 2024-03-26
### Added
- Add free fields var_01 .. var_02 and column meta data ([#41](https://github.com/ufechner7/KiteUtils.jl/pull/41))
