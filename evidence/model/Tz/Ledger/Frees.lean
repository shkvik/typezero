import Tz.Ledger.Puts

/-!
The acts that take away: a value is freed, a callee changes a list, an address is taken
out of a part of a block. After each the check still describes the machine.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- The parts of values after the value with this top is freed. -/
def deadTag (tag : Blk → Option Tag) (top : Blk) (x : Blk) : Option Tag :=
  (tag x).bind fun t => if t.top = top then none else some t

theorem deadTag_some {tag : Blk → Option Tag} {top x : Blk} {t : Tag} :
    deadTag tag top x = some t ↔ tag x = some t ∧ t.top ≠ top := by
  unfold deadTag
  cases was : tag x with
  | none => simp
  | some old =>
    by_cases gone : old.top = top
    · simp only [Option.bind_some, gone, ite_true, Option.some.injEq]
      constructor
      · intro wrong
        cases wrong
      · intro ⟨same, stays⟩
        exact absurd (same ▸ gone) stays
    · simp only [Option.bind_some, gone, ite_false, Option.some.injEq]
      constructor
      · intro same
        exact ⟨same, same ▸ gone⟩
      · intro both
        exact both.1

/-- The blocks under an alive root are the parts of its value. -/
theorem Fits.under_iff_top (fits : Fits frame guest origin place tag c m) {n : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (soft : root.frozen = false) {z : Blk} :
    (∃ t, Under m.cells root.shape (place n) t z) ↔ ∃ tz, tag z = some tz ∧ tz.top = place n := by
  constructor
  · intro ⟨t, under⟩
    obtain ⟨tz, known_z, _, top⟩ := fits.under_root known alive soft under
    exact ⟨tz, known_z, top⟩
  · intro ⟨tz, known_z, top⟩
    obtain ⟨k, other, found, _, here, under⟩ := fits.tag_under tz.level known_z rfl
    have same := (fits.one n k root other known found (here.trans top).symm soft).symm
    subst same
    rw [known] at found
    cases found
    exact ⟨tz.shape, under⟩

/-- Freeing the value of an alive root the way its shape says makes no memory error, and
frees just the parts of the value, unless the value is too deep for the machine. -/
theorem Fits.drops (fits : Fits frame guest origin place tag c m) (fuel : Nat) {n : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (soft : root.frozen = false) :
    (freeTree m.cells m.size fuel root.shape (place n) m.alive).Good m.alive
      fun z => ∃ tz, tag z = some tz ∧ tz.top = place n := by
  have top_tag := fits.roots n root known alive soft
  rcases free_tree fits.forest fuel m.alive top_tag (by
    intro t z under
    obtain ⟨tz, known_z, _⟩ := fits.under_root known alive soft under
    exact (fits.tops z tz known_z).1) with deep | ⟨after, done, after_is⟩
  · exact Or.inl deep
  refine Or.inr ⟨after, done, ?_⟩
  intro z
  rw [after_is z]
  dsimp only
  rw [fits.under_iff_top known alive soft]

/-- The value of a root of the function's own is freed. -/
theorem Fits.dead (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) (mine : root.lent = false)
    {after : Blk → Bool}
    (freed : ∀ z, after z = true ↔
      m.alive z = true ∧ ¬∃ tz, tag z = some tz ∧ tz.top = place n) :
    Fits frame guest origin place (deadTag tag (place n))
      (c.put n { root with alive := false }) { m with alive := after } ∧
      Kept frame guest m { m with alive := after } := by
  have soft : root.frozen = false := fits.soft_of_own known mine
  have after_root : ∀ {j : Nat} {now : Root},
      (c.put n { root with alive := false }).root j = some now →
      (j = n ∧ now = { root with alive := false }) ∨ (j ≠ n ∧ c.root j = some now) := by
    intro j now found
    dsimp only [Check.put] at found
    by_cases here : j = n
    · rw [if_yes here] at found
      exact Or.inl ⟨here, (Option.some.inj found).symm⟩
    · rw [if_no here] at found
      exact Or.inr ⟨here, found⟩
  have old_root : ∀ {j : Nat} {now : Root},
      (c.put n { root with alive := false }).root j = some now →
      ∃ was, c.root j = some was ∧ now.shape = was.shape ∧ now.lent = was.lent ∧
        now.frozen = was.frozen ∧ now.param = was.param ∧ now.srcs = was.srcs ∧
        now.stale = was.stale ∧ now.empty = was.empty ∧ (now.alive = true → was.alive = true) := by
    intro j now found
    rcases after_root found with ⟨here, shape⟩ | ⟨_, was⟩
    · rw [here, shape]
      exact ⟨root, known, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun wrong => by cases wrong⟩
    · exact ⟨now, was, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun live => live⟩
  have keep_root : ∀ {j : Nat} {was : Root}, c.root j = some was → j ≠ n →
      (c.put n { root with alive := false }).root j = some was := by
    intro j was found other
    dsimp only [Check.put]
    rw [if_no other]
    exact found
  have live_old : ∀ {j : Nat}, (c.put n { root with alive := false }).Live j →
      j ≠ n ∧ c.Live j := by
    intro j ⟨now, found, live⟩
    rcases after_root found with ⟨_, shape⟩ | ⟨other, was⟩
    · rw [shape] at live
      cases live
    · exact ⟨other, now, was, live⟩
  have live_new : ∀ {j : Nat}, c.Live j → j ≠ n →
      (c.put n { root with alive := false }).Live j := by
    intro j ⟨was, found, live⟩ other
    exact ⟨was, keep_root found other, live⟩
  have same_alive : ∀ {z : Blk}, (∀ tz, tag z = some tz → tz.top ≠ place n) →
      after z = m.alive z := by
    intro z apart
    cases value : m.alive z with
    | false =>
      cases now : after z with
      | false => rfl
      | true =>
        have was := ((freed z).mp now).1
        rw [value] at was
        cases was
    | true =>
      exact (freed z).mpr ⟨value, fun ⟨tz, known_z, top⟩ => apart tz known_z top⟩
  have kept : Kept frame guest m { m with alive := after } := by
    refine fits.kept (Nat.le_refl _) ?_ (fun z differ _ => absurd rfl differ) (fun _ _ => rfl)
      (fun _ _ _ _ _ _ _ _ _ _ _ _ inside => inside)
    intro z differ _
    apply Classical.byContradiction
    intro absent
    apply differ
    apply same_alive
    intro tz known_z top
    exact absent ⟨tz, n, root, known_z, known, top.symm, Or.inl mine⟩
  have inside_new : ∀ {tops : List Nat} {u : Shape} {y : Blk},
      Inside place tag c m.cells tops u y →
      Inside place (deadTag tag (place n)) (c.put n { root with alive := false }) m.cells
        tops u y := by
    intro tops u y inside living
    obtain ⟨t, among, within⟩ := inside fun t among => (live_old (living t among)).2
    obtain ⟨other, was, found_t, _⟩ := live_old (living t among)
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known_y, shape, top⟩ | ⟨view, found, frozen, under⟩
    · refine Or.inl ⟨tg, deadTag_some.mpr ⟨known_y, ?_⟩, shape, top⟩
      rw [top]
      exact fits.apart found_t known other soft
    · exact Or.inr ⟨view, keep_root found other, frozen, under⟩
  have fits_after : Fits frame guest origin place (deadTag tag (place n))
      (c.put n { root with alive := false }) { m with alive := after } := by
    constructor
    case unseen =>
      intro j far
      dsimp only [Check.put]
      have other : j ≠ n := by
        intro here
        have low := fits.known_lt known
        have beyond : c.next ≤ j := far
        omega
      rw [if_no other]
      exact fits.unseen j far
    case fresh =>
      intro z far
      cases now : after z with
      | false => exact now
      | true =>
        have was := ((freed z).mp now).1
        rw [fits.fresh z far] at was
        cases was
    case far => exact fits.far
    case low =>
      intro j now found
      obtain ⟨was, old, _⟩ := old_root found
      exact fits.low j was old
    case twin =>
      intro j j' ra rb found_a found_b soft_a soft_b same
      obtain ⟨was_a, old_a, _, _, frozen_a, _⟩ := old_root found_a
      obtain ⟨was_b, old_b, _, _, frozen_b, _⟩ := old_root found_b
      exact fits.twin j j' was_a was_b old_a old_b (frozen_a.symm.trans soft_a)
        (frozen_b.symm.trans soft_b) same
    case regs =>
      intro r
      exact (fits.regs r).mono (Nat.le_refl _) (fun _ _ => rfl)
        fun tops u y _ inside => inside_new inside
    case alive =>
      intro j now found
      try dsimp only
      rcases after_root found with ⟨here, shape⟩ | ⟨other, was⟩
      · rw [shape, here]
        cases value : after (place n) with
        | false => rfl
        | true =>
          exact absurd ⟨_, fits.roots n root known alive soft, rfl⟩
            ((freed (place n)).mp value).2
      · rw [← fits.alive j now was]
        apply same_alive
        intro tz known_z top
        have live : now.alive = true := by
          rw [← fits.alive j now was]
          exact (fits.tops _ tz known_z).1
        rcases fits.tagged_kind known_z was rfl with soft_j | ⟨_, _, _, pinned⟩
        · have tag_j := fits.roots j now was live soft_j
          rw [known_z] at tag_j
          cases tag_j
          exact other (fits.one j n now root was known top soft_j)
        · obtain ⟨ty, k, rk, known_y, _, _, found_k, _, soft_k, lent_k, here_k, _⟩ :=
            fits.pin_tag pinned
          rw [known_z] at known_y
          cases known_y
          have same := fits.one k n rk root found_k known (here_k.trans top) soft_k
          subst same
          rw [known] at found_k
          cases found_k
          rw [mine] at lent_k
          cases lent_k
    case roots =>
      intro j now found live soft_j
      rcases after_root found with ⟨_, shape⟩ | ⟨other, was⟩
      · rw [shape] at live
        cases live
      · exact deadTag_some.mpr
          ⟨fits.roots j now was live soft_j, fits.other was known other soft_j⟩
    case tops =>
      intro z t known_z
      obtain ⟨was, stays⟩ := deadTag_some.mp known_z
      obtain ⟨live, unframed, at_top, j, ⟨rj, found_j, alive_j⟩, here⟩ := fits.tops z t was
      refine ⟨?_, unframed, at_top, j, live_new ⟨rj, found_j, alive_j⟩ ?_, here⟩
      · try dsimp only
        rw [same_alive]
        · exact live
        · intro tz known' top
          rw [was] at known'
          cases known'
          exact stays top
      · intro is_n
        exact stays (here.symm.trans (is_n ▸ rfl))
    case down =>
      intro z t j u known_z own
      obtain ⟨was, stays⟩ := deadTag_some.mp known_z
      obtain ⟨nodup, kids⟩ := fits.down z t j u was own
      exact ⟨nodup, fun y inside => deadTag_some.mpr ⟨kids y inside, stays⟩⟩
    case sole =>
      intro z z' t t' j j' u u' y known_z known_z' own own' inside inside'
      exact fits.sole z z' t t' j j' u u' y (deadTag_some.mp known_z).1
        (deadTag_some.mp known_z').1 own own' inside inside'
    case up =>
      intro y t known_y deep
      obtain ⟨was, stays⟩ := deadTag_some.mp known_y
      obtain ⟨z, tz, j, known_z, top, level, own, inside⟩ := fits.up y t was deep
      exact ⟨z, tz, j, deadTag_some.mpr ⟨known_z, top ▸ stays⟩, top, level, own, inside⟩
    case owned =>
      intro z live unframed
      obtain ⟨was_alive, apart⟩ := (freed z).mp live
      obtain ⟨t, known_z⟩ := fits.owned z was_alive unframed
      exact ⟨t, deadTag_some.mpr ⟨known_z, fun top => apart ⟨t, known_z, top⟩⟩⟩
    case srcs =>
      intro j now found s among
      obtain ⟨was, old, _, _, _, _, same_srcs, _⟩ := old_root found
      exact fits.srcs j was old s (same_srcs ▸ among)
    case looks =>
      intro z t j u j' now known_z look found here sound y inside
      obtain ⟨was_z, _⟩ := deadTag_some.mp known_z
      obtain ⟨was, old, _, _, _, _, same_srcs, same_stale, _⟩ := old_root found
      rw [same_srcs]
      exact inside_new (fits.looks z t j u j' was was_z look old here (same_stale ▸ sound) y
        inside)
    case sized =>
      intro z t known_z
      exact fits.sized z t (deadTag_some.mp known_z).1
    case choice =>
      intro z t known_z
      exact fits.choice z t (deadTag_some.mp known_z).1
    case choices =>
      intro j now t y found frozen under
      rcases after_root found with ⟨_, shape⟩ | ⟨_, was⟩
      · exfalso
        rw [shape] at frozen
        have wrong : root.frozen = true := frozen
        rw [soft] at wrong
        cases wrong
      · exact fits.choices_kept kept was frozen under
    case empties =>
      intro j now found live soft_j e among
      obtain ⟨was, old, _, _, same_frozen, _, _, _, same_empty, was_live⟩ := old_root found
      exact fits.empties j was old (was_live live) (same_frozen.symm.trans soft_j) e
        (same_empty ▸ among)
    case outside => exact fits.outside
    case lents =>
      intro j now found lent soft_j
      obtain ⟨was, old, _, same_lent, same_frozen, _⟩ := old_root found
      exact fits.lents j was old (same_lent ▸ lent) (same_frozen.symm.trans soft_j)
    case guests =>
      intro z shape lent
      obtain ⟨j, was, found, here, live, is_lent, rest⟩ := fits.guests z shape lent
      have other : j ≠ n := by
        intro same
        rw [same, known] at found
        cases found
        rw [mine] at is_lent
        cases is_lent
      exact ⟨j, was, keep_root found other, here, live, is_lent, rest⟩
    case named =>
      intro j now e found role
      obtain ⟨was, old, same_shape, _, _, same_param, _⟩ := old_root found
      rw [same_shape]
      exact fits.named j was e old (same_param ▸ role)
    case views =>
      intro j now found frozen
      rcases after_root found with ⟨_, shape⟩ | ⟨_, was⟩
      · exfalso
        rw [shape] at frozen
        have wrong : root.frozen = true := frozen
        rw [soft] at wrong
        cases wrong
      · exact fits.view_kept kept was frozen
    case gazes =>
      intro j now t y e u found frozen sound under look z among
      rcases after_root found with ⟨_, shape⟩ | ⟨_, was⟩
      · exfalso
        rw [shape] at frozen
        have wrong : root.frozen = true := frozen
        rw [soft] at wrong
        cases wrong
      · exact inside_new (fits.gaze_kept kept was frozen sound under look z among)
    case firms =>
      refine fits.firms_after ?_
      intro r tops u firm seen
      refine ⟨firm, rfl, rfl, ?_⟩
      intro t _ root' found' alive'
      rcases after_root found' with ⟨_, shape⟩ | ⟨_, was⟩
      · rw [shape] at alive'
        cases alive'
      · exact ⟨root', was, alive', rfl, rfl, fun _ way => way⟩
    case notes =>
      refine fits.notes.grown (Nat.le_refl _) (fun _ _ _ found => ⟨found, rfl⟩)
        (fun _ _ _ found => ⟨found, rfl⟩) ?_ ?_ (fun _ _ _ _ _ _ _ _ _ _ inside => inside)
      · intro j now _ found live
        rcases after_root found with ⟨_, shape⟩ | ⟨_, was⟩
        · rw [shape] at live
          cases live
        · exact ⟨now, was, live, rfl, rfl, fun _ inside => inside⟩
      · intro j now far found
        rcases after_root found with ⟨here, _⟩ | ⟨_, was⟩
        · subst here
          exact (fits.no_far known far).elim
        · exact (fits.no_far was far).elim
  exact ⟨fits_after, kept⟩

theorem refilled_root {c : Check} {full : Nat → List Nat → List Nat} {note : Nat → Note}
    {j : Nat} {now : Root} (known : (c.refilled full note).root j = some now) :
    ∃ was, c.root j = some was ∧ now = { was with full := now.full } ∧
      now.full = full j was.full := by
  dsimp only [Check.refilled] at known
  cases found : c.root j with
  | none =>
    rw [found] at known
    cases known
  | some was =>
    rw [found] at known
    have is := Option.some.inj known
    rw [← is]
    exact ⟨was, rfl, rfl, rfl⟩

theorem refilled_known {c : Check} {full : Nat → List Nat → List Nat} {note : Nat → Note}
    {j : Nat} {was : Root} (known : c.root j = some was) :
    ∃ now, (c.refilled full note).root j = some now ∧ now = { was with full := now.full } := by
  dsimp only [Check.refilled]
  rw [known]
  exact ⟨{ was with full := full j was.full }, rfl, rfl⟩

theorem refilled_live {c : Check} {full : Nat → List Nat → List Nat} {note : Nat → Note}
    {j : Nat} : (c.refilled full note).Live j ↔ c.Live j := by
  constructor
  · intro ⟨now, known, alive⟩
    obtain ⟨was, found, same, _⟩ := refilled_root known
    rw [same] at alive
    exact ⟨was, found, alive⟩
  · intro ⟨was, known, alive⟩
    obtain ⟨now, found, same⟩ := refilled_known (full := full) (note := note) known
    exact ⟨now, found, by rw [same]; exact alive⟩

theorem Fits.refilled_inside (_ : Fits frame guest origin place tag c m) 
    {full : Nat → List Nat → List Nat} {note : Nat → Note} {tops : List Nat} {s : Shape} {x : Blk}
    (inside : Inside place tag c m.cells tops s x) :
    Inside place tag (c.refilled full note) m.cells tops s x := by
  refine inside.keep (fun _ _ => refilled_live.mp) (fun tg known top => ⟨tg, known, rfl, top⟩) ?_
  intro t _ root found frozen
  obtain ⟨now, found', is⟩ := refilled_known (full := full) (note := note) found
  exact ⟨now, found', by rw [is]; exact frozen, by rw [is], rfl, fun _ _ under => under⟩

/-- What is known of the parts that hold something may be anything true. -/
theorem Fits.refilled (fits : Fits frame guest origin place tag c m)
    {full : Nat → List Nat → List Nat} {note : Nat → Note}
    (notes : Notes place (c.refilled full note) m) :
    Fits frame guest origin place tag (c.refilled full note) m := by
  have inside_on : ∀ {tops : List Nat} {s : Shape} {x : Blk},
      Inside place tag c m.cells tops s x →
      Inside place tag (c.refilled full note) m.cells tops s x := fits.refilled_inside
  constructor
  case unseen =>
    intro j far
    dsimp only [Check.refilled]
    rw [fits.unseen j far]
    rfl
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro j now found
    obtain ⟨was, old, _⟩ := refilled_root found
    exact fits.low j was old
  case twin =>
    intro j k ra rb found_a found_b soft_a soft_b same
    obtain ⟨was_a, old_a, is_a, _⟩ := refilled_root found_a
    obtain ⟨was_b, old_b, is_b, _⟩ := refilled_root found_b
    rw [is_a] at soft_a
    rw [is_b] at soft_b
    exact fits.twin j k was_a was_b old_a old_b soft_a soft_b same
  case regs =>
    intro r
    exact (fits.regs r).mono (Nat.le_refl _) (fun _ _ => rfl) fun _ _ _ _ => inside_on
  case alive =>
    intro j now found
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is]
    exact fits.alive j was old
  case roots =>
    intro j now found alive soft
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at alive soft ⊢
    exact fits.roots j was old alive soft
  case tops =>
    intro x t known
    obtain ⟨alive, unframed, flat, j, live, here⟩ := fits.tops x t known
    exact ⟨alive, unframed, flat, j, refilled_live.mpr live, here⟩
  case down => exact fits.down
  case sole => exact fits.sole
  case up => exact fits.up
  case owned => exact fits.owned
  case srcs =>
    intro j now found
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is]
    exact fits.srcs j was old
  case looks =>
    intro x t i s j now known look found here sound y inside
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at sound ⊢
    exact inside_on (fits.looks x t i s j was known look old here sound y inside)
  case sized => exact fits.sized
  case choice => exact fits.choice
  case choices =>
    intro j now t y found frozen under
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at frozen under
    exact fits.choices j was t y old frozen under
  case empties =>
    intro j now found alive soft e among
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at alive soft among
    exact fits.empties j was old alive soft e among
  case outside => exact fits.outside
  case lents =>
    intro j now found lent soft
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at lent soft
    exact fits.lents j was old lent soft
  case guests =>
    intro x shape lent
    obtain ⟨j, was, old, here, alive, is_lent, same_shape, soft⟩ := fits.guests x shape lent
    obtain ⟨now, found, is⟩ := refilled_known (full := full) (note := note) old
    exact ⟨j, now, found, here, by rw [is]; exact alive, by rw [is]; exact is_lent,
      by rw [is]; exact same_shape, by rw [is]; exact soft⟩
  case named =>
    intro j now i found role
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at role ⊢
    exact fits.named j was i old role
  case views =>
    intro j now found frozen
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at frozen ⊢
    exact fits.views j was old frozen
  case gazes =>
    intro j now t y i s found frozen sound under look z inside
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at frozen sound under ⊢
    exact inside_on (fits.gazes j was t y i s old frozen sound under look z inside)
  case firms =>
    refine fits.firms_after ?_
    intro r tops s firm seen
    refine ⟨firm, rfl, rfl, ?_⟩
    intro t _ now found alive
    obtain ⟨was, old, is, _⟩ := refilled_root found
    rw [is] at alive ⊢
    exact ⟨was, old, alive, rfl, rfl, fun _ way => way⟩
  case notes => exact notes

theorem bared_root {c : Check} {n i : Nat} {root : Root} (known_n : c.root n = some root)
    {j : Nat} {now : Root} (known : (c.bared n root i).root j = some now) :
    ∃ was, c.root j = some was ∧ now = { was with empty := now.empty } ∧
      (now.empty = was.empty ∨ (j = n ∧ now.empty = i :: was.empty)) := by
  dsimp only [Check.bared, Check.put] at known
  by_cases here : j = n
  · rw [if_yes here] at known
    have is := Option.some.inj known
    subst here
    rw [← is]
    exact ⟨root, known_n, rfl, Or.inr ⟨rfl, rfl⟩⟩
  · rw [if_no here] at known
    exact ⟨now, known, rfl, Or.inl rfl⟩

theorem bared_known {c : Check} {n i : Nat} {root : Root} (known_n : c.root n = some root)
    {j : Nat} {was : Root} (known : c.root j = some was) :
    ∃ now, (c.bared n root i).root j = some now ∧ now = { was with empty := now.empty } := by
  dsimp only [Check.bared, Check.put]
  by_cases here : j = n
  · subst here
    rw [known_n] at known
    cases known
    rw [if_yes rfl]
    exact ⟨_, rfl, rfl⟩
  · rw [if_no here]
    exact ⟨was, known, rfl⟩

theorem bared_live {c : Check} {n i : Nat} {root : Root} (known_n : c.root n = some root)
    {j : Nat} : (c.bared n root i).Live j ↔ c.Live j := by
  constructor
  · intro ⟨now, known, alive⟩
    obtain ⟨was, found, same, _⟩ := bared_root known_n known
    rw [same] at alive
    exact ⟨was, found, alive⟩
  · intro ⟨was, known, alive⟩
    obtain ⟨now, found, same⟩ := bared_known (i := i) known_n known
    exact ⟨now, found, by rw [same]; exact alive⟩

/-- A part that has no cell is known to be empty from then on. -/
theorem Fits.bared (fits : Fits frame guest origin place tag c m) {n i : Nat} {root : Root}
    (known_n : c.root n = some root) (hollow : m.cells (place n) i = []) :
    Fits frame guest origin place tag (c.bared n root i) m := by
  have inside_on : ∀ {tops : List Nat} {s : Shape} {x : Blk},
      Inside place tag c m.cells tops s x →
      Inside place tag (c.bared n root i) m.cells tops s x := by
    intro tops s x inside
    refine inside.keep (fun _ _ => (bared_live known_n).mp)
      (fun tg known top => ⟨tg, known, rfl, top⟩) ?_
    intro t _ old found frozen
    obtain ⟨now, found', is⟩ := bared_known (i := i) known_n found
    exact ⟨now, found', by rw [is]; exact frozen, by rw [is], rfl, fun _ _ under => under⟩
  constructor
  case unseen =>
    intro j far
    cases found : (c.bared n root i).root j with
    | none => rfl
    | some now =>
      obtain ⟨was, old, _⟩ := bared_root known_n found
      rw [fits.unseen j far] at old
      cases old
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro j now found
    obtain ⟨was, old, _⟩ := bared_root known_n found
    exact fits.low j was old
  case twin =>
    intro j k ra rb found_a found_b soft_a soft_b same
    obtain ⟨was_a, old_a, is_a, _⟩ := bared_root known_n found_a
    obtain ⟨was_b, old_b, is_b, _⟩ := bared_root known_n found_b
    rw [is_a] at soft_a
    rw [is_b] at soft_b
    exact fits.twin j k was_a was_b old_a old_b soft_a soft_b same
  case regs =>
    intro r
    exact (fits.regs r).mono (Nat.le_refl _) (fun _ _ => rfl) fun _ _ _ _ => inside_on
  case alive =>
    intro j now found
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is]
    exact fits.alive j was old
  case roots =>
    intro j now found alive soft
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at alive soft ⊢
    exact fits.roots j was old alive soft
  case tops =>
    intro x t known
    obtain ⟨alive, unframed, flat, j, live, here⟩ := fits.tops x t known
    exact ⟨alive, unframed, flat, j, (bared_live known_n).mpr live, here⟩
  case down => exact fits.down
  case sole => exact fits.sole
  case up => exact fits.up
  case owned => exact fits.owned
  case srcs =>
    intro j now found
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is]
    exact fits.srcs j was old
  case looks =>
    intro x t e s j now known look found here sound y inside
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at sound ⊢
    exact inside_on (fits.looks x t e s j was known look old here sound y inside)
  case sized => exact fits.sized
  case choice => exact fits.choice
  case choices =>
    intro j now t y found frozen under
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at frozen under
    exact fits.choices j was t y old frozen under
  case empties =>
    intro j now found alive soft e among
    obtain ⟨was, old, is, either⟩ := bared_root known_n found
    rw [is] at alive soft
    rcases either with same | ⟨here, more⟩
    · rw [same] at among
      exact fits.empties j was old alive soft e among
    · rw [more] at among
      rcases List.mem_cons.mp among with new | known
      · rw [new, here]
        exact hollow
      · exact fits.empties j was old alive soft e known
  case outside => exact fits.outside
  case lents =>
    intro j now found lent soft
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at lent soft
    exact fits.lents j was old lent soft
  case guests =>
    intro x shape lent
    obtain ⟨j, was, old, here, alive, is_lent, same_shape, soft⟩ := fits.guests x shape lent
    obtain ⟨now, found, is⟩ := bared_known (i := i) known_n old
    exact ⟨j, now, found, here, by rw [is]; exact alive, by rw [is]; exact is_lent,
      by rw [is]; exact same_shape, by rw [is]; exact soft⟩
  case named =>
    intro j now e found role
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at role ⊢
    exact fits.named j was e old role
  case views =>
    intro j now found frozen
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at frozen ⊢
    exact fits.views j was old frozen
  case gazes =>
    intro j now t y e s found frozen sound under look z inside
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at frozen sound under ⊢
    exact inside_on (fits.gazes j was t y e s old frozen sound under look z inside)
  case firms =>
    refine fits.firms_after ?_
    intro r tops s firm seen
    refine ⟨firm, rfl, rfl, ?_⟩
    intro t _ now found alive
    obtain ⟨was, old, is, _⟩ := bared_root known_n found
    rw [is] at alive ⊢
    exact ⟨was, old, alive, rfl, rfl, fun _ way => way⟩
  case notes =>
    refine ⟨fits.notes.low_way, fits.notes.low_came, ?_, ?_, ?_⟩
    · intro r j e x now way value found alive
      obtain ⟨was, old, is, _⟩ := bared_root known_n found
      rw [is] at alive ⊢
      exact fits.notes.ways r j e x was way value old alive
    · intro r j e now came value found alive
      obtain ⟨was, old, is, _⟩ := bared_root known_n found
      rw [is] at alive
      exact fits.notes.cames r j e was came value old alive
    · intro j now e found alive inside
      obtain ⟨was, old, is, _⟩ := bared_root known_n found
      rw [is] at alive inside
      exact fits.notes.fulls j was e old alive inside

/-- A register that was read from a part holds an address, so the part holds something. -/
theorem Fits.filling {r : Nat} {tops : List Nat} {s : Shape}
    (fits : Fits frame guest origin place tag ((c.set r (.item tops s)).noted r (c.firm r)) m)
    (at_r : NoteAt place c m r (c.note r))
    (some_cell : ∀ n i root, (c.note r).came = some (n, i) → c.root n = some root →
      root.alive = true → m.cells (place n) i ≠ []) :
    Fits frame guest origin place tag (c.filled r tops s) m := by
  have marked := fits.remarked r (note := c.note r)
    ⟨at_r.low_way, at_r.low_came, at_r.way, at_r.came⟩
  refine marked.refilled ⟨marked.notes.low_way, marked.notes.low_came, ?_, ?_, ?_⟩
  · intro x n i y now noted value known alive
    obtain ⟨was, old, is, _⟩ := refilled_root known
    rw [is] at alive ⊢
    exact marked.notes.ways x n i y was noted value old alive
  · intro x n i now noted value known alive
    obtain ⟨was, old, is, _⟩ := refilled_root known
    rw [is] at alive
    exact marked.notes.cames x n i was noted value old alive
  · intro n now i known alive inside
    obtain ⟨was, old, is, full⟩ := refilled_root known
    rw [is] at alive
    rw [full] at inside
    cases came : (c.note r).came with
    | none =>
      simp only [came] at inside
      exact marked.notes.fulls n was i old alive inside
    | some pair =>
      obtain ⟨k, j⟩ := pair
      simp only [came] at inside
      by_cases here : n = k
      · rw [if_yes here] at inside
        rcases List.mem_cons.mp inside with new | before
        · rw [here, new]
          rw [here] at old
          exact some_cell k j was came old alive
        · exact marked.notes.fulls n was i old alive before
      · rw [if_no here] at inside
        exact marked.notes.fulls n was i old alive inside

/-- What was added to a part of a whole value is there, so the part holds something. -/
theorem Fits.brim (fits : Fits frame guest origin place tag c m) {a i : Nat}
    (some_cell : ∀ b, m.target a = some b → m.cells b i ≠ []) :
    Fits frame guest origin place tag (c.brim a i) m := by
  unfold Check.brim
  cases owner : c.owner a with
  | none => exact fits
  | some pair =>
    obtain ⟨n, root⟩ := pair
    have filled := some_cell (place n) (fits.target owner).2
    refine fits.refilled ⟨fits.notes.low_way, fits.notes.low_came, ?_, ?_, ?_⟩
    · intro x k j y now noted value known alive
      obtain ⟨was, old, is, _⟩ := refilled_root known
      rw [is] at alive ⊢
      exact fits.notes.ways x k j y was noted value old alive
    · intro x k j now noted value known alive
      obtain ⟨was, old, is, _⟩ := refilled_root known
      rw [is] at alive
      exact fits.notes.cames x k j was noted value old alive
    · intro k now j known alive inside
      obtain ⟨was, old, is, full⟩ := refilled_root known
      rw [is] at alive
      rw [full] at inside
      by_cases here : k = n
      · rw [if_yes here] at inside
        rcases List.mem_cons.mp inside with new | before
        · rw [here, new]
          exact filled
        · exact fits.notes.fulls k was j old alive before
      · rw [if_no here] at inside
        exact fits.notes.fulls k was j old alive inside

theorem Check.drained_is (c : Check) (n : Nat) (spares : Nat → Bool) :
    c.drained n spares =
      c.refilled (fun j full => if j = n then full.filter spares else full)
        (c.drained n spares).note := by
  unfold Check.drained Check.refilled
  dsimp only
  congr 1
  funext j
  cases c.root j with
  | none => rfl
  | some root =>
    dsimp only [Option.map_some]
    by_cases here : j = n
    · rw [if_yes here, if_yes here]
    · rw [if_no here, if_no here]

theorem drained_root {c : Check} {n j : Nat} {spares : Nat → Bool} {now : Root}
    (known : (c.drained n spares).root j = some now) :
    ∃ was, c.root j = some was ∧ now = { was with full := now.full } ∧
      ∀ i ∈ now.full, i ∈ was.full ∧ (j = n → spares i = true) := by
  dsimp only [Check.drained] at known
  cases found : c.root j with
  | none =>
    rw [found] at known
    cases known
  | some was =>
    rw [found] at known
    refine ⟨was, rfl, ?_⟩
    have is := Option.some.inj known
    dsimp only at is
    by_cases here : j = n
    · rw [if_yes here] at is
      rw [← is]
      refine ⟨rfl, fun i inside => ?_⟩
      have both := List.mem_filter.mp inside
      exact ⟨both.1, fun _ => both.2⟩
    · rw [if_no here] at is
      rw [← is]
      exact ⟨rfl, fun i inside => ⟨inside, fun same => absurd same here⟩⟩

theorem drained_known {c : Check} {n j : Nat} {spares : Nat → Bool} {was : Root}
    (known : c.root j = some was) :
    ∃ now, (c.drained n spares).root j = some now ∧ now = { was with full := now.full } := by
  dsimp only [Check.drained]
  rw [known]
  by_cases here : j = n
  · refine ⟨{ was with full := was.full.filter spares }, ?_, rfl⟩
    simp only [Option.map_some]
    rw [if_yes here]
  · refine ⟨was, ?_, rfl⟩
    simp only [Option.map_some]
    rw [if_no here]

theorem drained_live {c : Check} {n j : Nat} {spares : Nat → Bool} :
    (c.drained n spares).Live j ↔ c.Live j := by
  constructor
  · intro ⟨now, known, alive⟩
    obtain ⟨was, found, same, _⟩ := drained_root known
    rw [same] at alive
    exact ⟨was, found, alive⟩
  · intro ⟨was, known, alive⟩
    obtain ⟨now, found, same⟩ := drained_known (n := n) (spares := spares) known
    exact ⟨now, found, by rw [same]; exact alive⟩

theorem Fits.drained_inside (fits : Fits frame guest origin place tag c m) {n : Nat}
    {spares : Nat → Bool} {tops : List Nat} {s : Shape} {x : Blk}
    (inside : Inside place tag c m.cells tops s x) :
    Inside place tag (c.drained n spares) m.cells tops s x := by
  rw [c.drained_is n spares]
  exact fits.refilled_inside inside

/-- Knowing less of what is full is no harm. -/
theorem Fits.drained (fits : Fits frame guest origin place tag c m) (n : Nat)
    (spares : Nat → Bool) : Fits frame guest origin place tag (c.drained n spares) m := by
  have notes : Notes place (c.drained n spares) m := by
    refine fits.notes.grown (Nat.le_refl _) (fun _ _ _ found => ⟨found, rfl⟩)
      (fun _ _ _ found => ⟨(Note.came_left found).1, rfl⟩) ?_ ?_
      (fun _ _ _ _ _ _ _ _ _ _ inside => inside)
    · intro j now _ found alive
      obtain ⟨was, old, is, full⟩ := drained_root found
      refine ⟨was, old, by rw [is] at alive; exact alive, by rw [is], rfl,
        fun i inside => (full i inside).1⟩
    · intro j now far found
      obtain ⟨was, old, _⟩ := drained_root found
      exact (fits.no_far old far).elim
  rw [c.drained_is n spares] at notes ⊢
  exact fits.refilled notes

/-- A look is taken out of a looking part, or the part is written over with fewer
looks: nothing the check knows changes, when it does not hold the part for full. -/
theorem Fits.unlooked (fits : Fits frame guest origin place tag c m) {n i : Nat} {list : Root}
    {s : Shape} {b : Blk} {tb : Tag} {items : List Blk} (known_n : c.root n = some list)
    (soft : list.frozen = false) (known_b : tag b = some tb) (top_b : tb.top = place n)
    (part : tb.shape.part i = some (.look s)) (sub : ∀ y ∈ items, y ∈ m.cells b i)
    (free_full : ∀ j ∈ list.full, ¬(place n = b ∧ j = i))
    (free_came : ∀ r j, (c.note r).came = some (n, j) → ¬(place n = b ∧ j = i)) :
    Fits frame guest origin place tag c (m.write b i items) ∧
      Kept frame guest m (m.write b i items) := by
  have cells_at : ∀ (z : Blk) (j : Nat), (m.write b i items).cells z j =
      if z = b ∧ j = i then items else m.cells z j := fun _ _ => rfl
  have own_cells : ∀ {z : Blk} {t : Tag} {j : Nat} {u : Shape}, tag z = some t →
      t.shape.part j = some (.own u) → (m.write b i items).cells z j = m.cells z j := by
    intro z t j u known own
    rw [cells_at]
    by_cases here : z = b ∧ j = i
    · exfalso
      rw [here.1, known_b] at known
      cases known
      rw [here.2, part] at own
      cases own
    · rw [if_no here]
  have less : ∀ {z : Blk} {j : Nat} {y : Blk}, y ∈ (m.write b i items).cells z j →
      y ∈ m.cells z j := by
    intro z j y among
    rw [cells_at] at among
    by_cases here : z = b ∧ j = i
    · rw [if_yes here] at among
      rw [here.1, here.2]
      exact sub y among
    · rw [if_no here] at among
      exact among
  have kept : Kept frame guest m (m.write b i items) := by
    refine fits.kept (Nat.le_refl _) (fun z differ _ => absurd rfl differ) ?_ (fun _ _ => rfl)
      (fun j rj fj aj _ _ u y e above fixed_e z inside =>
        fits.fixed_write known_b (fun fixed => by
          obtain ⟨own, is_own⟩ := Shape.fixed_own fixed
          rw [part] at is_own
          cases is_own) fj aj above fixed_e z inside)
    intro z differ _
    have here : z = b := by
      apply Classical.byContradiction
      intro other
      apply differ
      funext j
      rw [cells_at, if_no (fun both => other both.1)]
    exact ⟨tb, n, list, here ▸ known_b, known_n, top_b.symm, soft,
      Or.inr (Or.inl ⟨i, _, part, Shape.look_loose part⟩)⟩
  have fits_after : Fits frame guest origin place tag c (m.write b i items) := by
    constructor
    case unseen => exact fits.unseen
    case fresh => exact fits.fresh
    case far => exact fun z j y among => fits.far z j y (less among)
    case low => exact fits.low
    case twin => exact fits.twin
    case regs =>
      intro r
      exact (fits.regs r).mono (Nat.le_refl _) (fun _ _ => rfl)
        fun tops u y _ inside => fits.inside_kept kept inside
    case alive => exact fits.alive
    case roots => exact fits.roots
    case tops => exact fits.tops
    case down =>
      intro z t j u known own
      rw [own_cells known own]
      exact fits.down z t j u known own
    case sole =>
      intro z z' t t' j j' u u' y known known' own own' among among'
      rw [own_cells known own] at among
      rw [own_cells known' own'] at among'
      exact fits.sole z z' t t' j j' u u' y known known' own own' among among'
    case up =>
      intro y t known deep
      obtain ⟨z, tz, j, known_z, top, level, own, among⟩ := fits.up y t known deep
      refine ⟨z, tz, j, known_z, top, level, own, ?_⟩
      rw [own_cells known_z own]
      exact among
    case owned => exact fits.owned
    case srcs => exact fits.srcs
    case looks =>
      intro z t j u j' root known look found here sound y among
      exact fits.inside_kept kept
        (fits.looks z t j u j' root known look found here sound y (less among))
    case sized => exact fits.sized
    case choice =>
      intro z t known choice
      obtain ⟨j, picked, full⟩ := fits.choice z t known choice
      obtain ⟨u, own⟩ := Shape.fixed_own (Shape.picked_fixed picked)
      refine ⟨j, picked, ?_⟩
      rw [own_cells known own]
      exact full
    case choices =>
      intro j root t y found frozen under
      exact fits.choices_kept kept found frozen under
    case empties =>
      intro j root found alive soft_j e among
      have was := fits.empties j root found alive soft_j e among
      cases now : (m.write b i items).cells (place j) e with
      | nil => rfl
      | cons y rest =>
        have inside : y ∈ m.cells (place j) e := less (by rw [now]; exact List.mem_cons_self)
        rw [was] at inside
        cases inside
    case outside => exact fits.outside
    case lents => exact fits.lents
    case guests => exact fits.guests
    case named => exact fits.named
    case views =>
      intro j root found frozen
      exact fits.view_kept kept found frozen
    case gazes =>
      intro j root t y e u found frozen sound under look z among
      exact fits.inside_kept kept
        (fits.gaze_kept kept found frozen sound under look z among)
    case firms =>
      refine fits.firms_after ?_
      intro r tops u firm seen
      refine ⟨firm, rfl, rfl, ?_⟩
      intro t _ root' found' alive'
      refine ⟨root', found', alive', rfl, rfl, ?_⟩
      intro y way
      refine fits.firm_write known_b ?_ found' alive' way
      intro fixed
      obtain ⟨own, is_own⟩ := Shape.fixed_own fixed
      rw [part] at is_own
      cases is_own
    case notes =>
      refine fits.notes.after (Nat.le_refl _) (fun _ _ _ found => ⟨found, rfl⟩)
        (fun _ _ _ found => ⟨found, rfl⟩)
        (fun _ root _ found alive => ⟨root, found, alive, rfl, rfl, fun _ inside => inside⟩)
        (fun _ _ far found => (fits.no_far found far).elim) ?_ ?_
      · intro r j e x root _ _ found alive _ below
        refine below.along fun u y k v w _ above own inside _ => ?_
        cases frozen : root.frozen with
        | false =>
          obtain ⟨ty, known_y, shape_y, _⟩ := fits.under_root found alive frozen above
          rw [own_cells known_y (shape_y ▸ own)]
          exact inside
        | true =>
          have same := fits.view_cells kept found frozen above
          rw [same]
          exact inside
      · intro j root e found alive still some_cell
        cases frozen : root.frozen with
        | true =>
          rw [fits.view_cells kept found frozen .self]
          exact some_cell
        | false =>
          have other : ¬(place j = b ∧ e = i) := by
            intro both
            have tagged := fits.roots j root found alive frozen
            rw [both.1, known_b] at tagged
            cases tagged
            have is_n : n = j :=
              fits.one n j list root known_n found (top_b.symm.trans both.1.symm) soft
            subst is_n
            rw [known_n] at found
            cases found
            obtain ⟨root', found', either⟩ := still
            rcases either with inside | ⟨r, came⟩
            · rw [known_n] at found'
              cases found'
              exact free_full e inside both
            · exact free_came r e came both
          rw [cells_at, if_no other]
          exact some_cell
  exact ⟨fits_after, kept⟩

theorem free_all_plain : ∀ (l : List Blk) (alive : Blk → Bool), l.Nodup →
    (∀ x ∈ l, alive x = true) →
    freeAll (fun _ alive => .ok alive) l alive = .ok (fun x => decide (x ∉ l) && alive x)
  | [], alive, _, _ => by simp [freeAll]
  | x :: rest, alive, nodup, all => by
    have here : alive x = true := all x (by simp)
    have parts := List.nodup_cons.mp nodup
    have step := free_all_plain rest (fun y => y != x && alive y) parts.2 (by
      intro y inside
      have other : y ≠ x := fun same => parts.1 (same ▸ inside)
      simp [other, all y (by simp [inside])])
    simp only [freeAll, here, ite_true, step, Freed.ok.injEq]
    funext z
    by_cases a : z = x <;> by_cases b : z ∈ rest <;> simp [a, b]

theorem changed_root {c : Check} {n j : Nat} {keep spares sides : Nat → Bool} {now : Root}
    (known : (c.changed n keep spares sides).root j = some now) :
    ∃ was, c.root j = some was ∧ now.alive = was.alive ∧ now.shape = was.shape ∧
      now.lent = was.lent ∧ now.frozen = was.frozen ∧ now.param = was.param ∧
      now.srcs = was.srcs ∧ (now.stale = false → was.stale = false ∧ n ∉ was.srcs) ∧
      ∀ e ∈ now.empty, j ≠ n ∧ e ∈ was.empty := by
  dsimp only [Check.changed] at known
  cases found : c.root j with
  | none =>
    rw [found] at known
    cases known
  | some was =>
    rw [found] at known
    refine ⟨was, rfl, ?_⟩
    have marked : ∀ (base : Root), base = was.marked n →
        base.alive = was.alive ∧ base.shape = was.shape ∧ base.lent = was.lent ∧
          base.frozen = was.frozen ∧ base.param = was.param ∧ base.srcs = was.srcs ∧
          (base.stale = false → was.stale = false ∧ n ∉ was.srcs) ∧
          base.empty = was.empty := by
      intro base is
      rw [is]
      unfold Root.marked
      by_cases among : n ∈ was.srcs
      · rw [if_yes among]
        exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, (fun wrong => Bool.noConfusion wrong), rfl⟩
      · rw [if_no among]
        exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, fun sound => ⟨sound, among⟩, rfl⟩
    obtain ⟨alive, shape, lent, frozen, param, srcs, stale, empty⟩ := marked _ rfl
    by_cases here : j = n
    · have is : ({ was.marked n with empty := [], full := was.full.filter spares } : Root) =
          now := by
        simpa [here] using known
      rw [← is]
      exact ⟨alive, shape, lent, frozen, param, srcs, stale, fun e among => by cases among⟩
    · have is : was.marked n = now := by simpa [here] using known
      rw [← is]
      exact ⟨alive, shape, lent, frozen, param, srcs, stale,
        fun e among => ⟨here, empty ▸ among⟩⟩

theorem changed_full {c : Check} {n j : Nat} {keep spares sides : Nat → Bool} {now was : Root}
    (known : (c.changed n keep spares sides).root j = some now) (found : c.root j = some was) :
    ∀ i ∈ now.full, i ∈ was.full ∧ (j = n → spares i = true) := by
  dsimp only [Check.changed] at known
  rw [found] at known
  have is := Option.some.inj known
  dsimp only at is
  by_cases here : j = n
  · rw [if_yes here] at is
    rw [← is]
    intro i inside
    have both := List.mem_filter.mp inside
    exact ⟨both.1, fun _ => both.2⟩
  · rw [if_no here] at is
    rw [← is]
    intro i inside
    refine ⟨?_, fun same => absurd same here⟩
    unfold Root.marked at inside
    split at inside <;> exact inside

theorem changed_known {c : Check} {n j : Nat} {keep spares sides : Nat → Bool} {was : Root}
    (known : c.root j = some was) :
    ∃ now, (c.changed n keep spares sides).root j = some now ∧ now.alive = was.alive ∧
      now.shape = was.shape ∧ now.lent = was.lent ∧ now.frozen = was.frozen ∧
      now.param = was.param := by
  have marked : (was.marked n).alive = was.alive ∧ (was.marked n).shape = was.shape ∧
      (was.marked n).lent = was.lent ∧ (was.marked n).frozen = was.frozen ∧
      (was.marked n).param = was.param := by
    unfold Root.marked
    split <;> exact ⟨rfl, rfl, rfl, rfl, rfl⟩
  dsimp only [Check.changed]
  rw [known]
  by_cases here : j = n
  · refine ⟨{ was.marked n with empty := [], full := was.full.filter spares }, ?_, marked⟩
    simp only [Option.map_some]
    rw [if_yes here]
  · refine ⟨was.marked n, ?_, marked⟩
    simp only [Option.map_some]
    rw [if_no here]

theorem changed_live {c : Check} {n j : Nat} {keep spares sides : Nat → Bool} :
    (c.changed n keep spares sides).Live j ↔ c.Live j := by
  constructor
  · intro ⟨now, known, alive⟩
    obtain ⟨was, found, same, _⟩ := changed_root known
    exact ⟨was, found, same ▸ alive⟩
  · intro ⟨was, known, alive⟩
    obtain ⟨now, found, same, _⟩ := changed_known (n := n) known
    exact ⟨now, found, same.trans alive⟩

/-- What the registers hold after the value of the root `n` lost blocks: what pointed into
it is not known any more, the rest is as it was wherever the parts of other values are as
they were. A register that is kept though it points into the value needs its own reason. -/
theorem Agrees.changed {place' : Nat → Blk} {tag' : Blk → Option Tag} {c' : Check}
    {cells cells' : Blk → Nat → List Blk} {n r : Nat} {keep spares sides : Nat → Bool}
    {v : Val} (agree : Agrees place tag c cells (c.seen r) v) (next : c.next ≤ c'.next)
    (same : ∀ j, j < c.next → place' j = place j)
    (inside : ∀ tops u y, (∀ t ∈ tops, t < c.next) →
      (n ∉ tops ∨ (keep r = true ∧ v = .ptr y ∧
        (c.seen r = .item tops u ∨ c.seen r = .loose tops u))) →
      Inside place tag c cells tops u y → Inside place' tag' c' cells' tops u y) :
    Agrees place' tag' c' cells' ((c.changed n keep spares sides).seen r) v := by
  dsimp only [Check.changed]
  cases seen : c.seen r with
  | null => rw [seen] at agree; exact agree
  | plain => rw [seen] at agree; exact agree
  | gone => trivial
  | root j =>
    rw [seen] at agree
    refine ⟨Nat.lt_of_lt_of_le agree.1 next, ?_⟩
    rw [same j agree.1]
    exact agree.2
  | item tops u =>
    rw [seen] at agree
    try dsimp only
    by_cases lost : n ∈ tops ∧ keep r = false
    · rw [if_yes lost]
      trivial
    · rw [if_no lost]
      obtain ⟨low, x, value, was⟩ := agree
      have why : n ∉ tops ∨ (keep r = true ∧ v = .ptr x ∧
          (Seen.item tops u = .item tops u ∨ Seen.item tops u = .loose tops u)) := by
        by_cases among : n ∈ tops
        · refine Or.inr ⟨?_, value, Or.inl rfl⟩
          cases kept : keep r with
          | true => rfl
          | false => exact absurd ⟨among, kept⟩ lost
        · exact Or.inl among
      exact ⟨fun t at_t => Nat.lt_of_lt_of_le (low t at_t) next, x, value,
        inside tops u x low (seen ▸ why) was⟩
  | loose tops u =>
    rw [seen] at agree
    try dsimp only
    by_cases lost : n ∈ tops ∧ keep r = false
    · rw [if_yes lost]
      trivial
    · rw [if_no lost]
      obtain ⟨low, either⟩ := agree
      refine ⟨fun t at_t => Nat.lt_of_lt_of_le (low t at_t) next, ?_⟩
      rcases either with nothing | ⟨x, value, was⟩
      · exact Or.inl nothing
      · have why : n ∉ tops ∨ (keep r = true ∧ v = .ptr x ∧
            (Seen.loose tops u = .item tops u ∨ Seen.loose tops u = .loose tops u)) := by
          by_cases among : n ∈ tops
          · refine Or.inr ⟨?_, value, Or.inr rfl⟩
            cases kept : keep r with
            | true => rfl
            | false => exact absurd ⟨among, kept⟩ lost
          · exact Or.inl among
        exact Or.inr ⟨x, value, inside tops u x low (seen ▸ why) was⟩

end Tz.Ledger
