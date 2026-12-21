import Tz.Ledger.Takes

/-!
The proof: a function the check lets pass makes no memory error and leaves no block alive,
whatever the callees do within their notes.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)} {origin : Nat → Option Blk}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- What a step of the machine must be for the check to describe it still, and for what
the function may not touch to stay as it was. -/
def Step.Fits (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool)) (origin : Nat → Option Blk)
    (c : Check) (m : Machine) : Step → Prop
  | .next after =>
    (∃ place tag, Tz.Ledger.Fits frame guest origin place tag c after) ∧ Kept frame guest m after
  | .stop => True
  | .error => False

theorem write_same {m : Machine} {b : Blk} {i : Nat} {items : List Blk}
    (same : m.cells b i = items) : m.write b i items = m := by
  cases m with
  | mk reg alive cells size next =>
    have equal : (fun y j => if y = b ∧ j = i then items else cells y j) = cells := by
      funext y j
      by_cases here : y = b ∧ j = i
      · rw [if_yes here, here.1, here.2]
        exact same.symm
      · rw [if_no here]
    simp only [Machine.write, equal]

/-- The looks held in the value of a root that can be read point at parts of values of the
roots it looks into. -/
theorem part_of_target {m : Machine} {a i : Nat} {b : Blk} (target : m.target a = some b)
    (room : i < m.size b) : m.part a i = some b := by
  simp [Machine.part, target, room]

theorem clear_some {c : Check} {n : Nat} (clear : c.clear n = true) :
    ∃ root, c.root n = some root ∧ root.alive = true ∧ root.stale = false ∧
      ∀ k ∈ root.srcs, c.Live k := by
  unfold Check.clear at clear
  cases known : c.root n with
  | none => simp [known] at clear
  | some root =>
    simp only [known, Bool.and_eq_true, Bool.not_eq_true', List.all_eq_true] at clear
    exact ⟨root, rfl, clear.1.1, clear.1.2, fun k among => live_iff.mp (clear.2 k among)⟩

/-- What the check says a cell of a part points at is true of every cell of the part. -/
theorem Fits.reach (fits : Fits frame guest origin place tag c m) {a i : Nat}
    {tops : List Nat} {s : Shape} (found : c.reach a i = some (tops, s)) :
    ∃ b, m.reg a = .ptr b ∧ m.part a i = some b ∧ (∀ t ∈ tops, t < c.next) ∧
      ∀ y ∈ m.cells b i, m.alive y = true ∧ Inside place tag c tops s y := by
  unfold Check.reach at found
  cases node : c.node a with
  | none => simp [node] at found
  | some pair =>
    obtain ⟨names, shape⟩ := pair
    simp only [node] at found
    obtain ⟨b, tb, value, target, known_b, shape_b, ⟨t0, among0, top0⟩, living⟩ := fits.node node
    cases part : shape.part i with
    | none => simp [part] at found
    | some kind =>
      refine ⟨b, value, part_of_target target (fits.room known_b (shape_b ▸ part)), ?_⟩
      cases kind with
      | own u =>
        simp only [part, Option.some.injEq, Prod.mk.injEq] at found
        obtain ⟨same_tops, same_shape⟩ := found
        subst same_tops
        subst same_shape
        refine ⟨fun t among => ?_, fun y inside => ?_⟩
        · obtain ⟨root, known, _⟩ := living t among
          exact fits.known_lt known
        · have kid := (fits.down b tb i u known_b (shape_b ▸ part)).2 y inside
          exact ⟨(fits.tops y _ kid).1, fun _ => ⟨_, kid, rfl, t0, among0, top0⟩⟩
      | look u =>
        simp only [part] at found
        unfold Check.views at found
        by_cases all : names.all c.clear = true
        · rw [if_yes all] at found
          simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at found
          obtain ⟨same_tops, same_shape⟩ := found
          subst same_tops
          subst same_shape
          have clear_of : ∀ t ∈ names, ∃ root, c.root t = some root ∧ root.alive = true ∧
              root.stale = false ∧ ∀ k ∈ root.srcs, c.Live k :=
            fun t among => clear_some (List.all_eq_true.mp all t among)
          refine ⟨fun t among => ?_, fun y inside => ?_⟩
          · obtain ⟨name, at_name, inside⟩ := List.mem_flatMap.mp among
            obtain ⟨root, known, _⟩ := clear_of name at_name
            rw [known] at inside
            exact fits.srcs name root known t inside
          · obtain ⟨root, known, _, sound, sources⟩ := clear_of t0 among0
            obtain ⟨ty, known_y, shape_y, k, among_k, top_k⟩ :=
              fits.looks b tb i u t0 root known_b (shape_b ▸ part) known top0.symm sound y
                inside sources
            refine ⟨(fits.tops y ty known_y).1, fun _ => ⟨ty, known_y, shape_y, k, ?_, top_k⟩⟩
            exact List.mem_flatMap.mpr ⟨t0, among0, by rw [known]; exact among_k⟩
        · rw [if_no all] at found
          simp at found

/-- An address the check lets be added to a part of a block is added: the machine makes no
memory error, and the check describes it after. -/
theorem added_fits (fits : Fits frame guest origin place tag c m) {a i v : Nat}
    {after : Check} (passed : c.added a i v = some after) :
    ∃ b x, m.target a = some b ∧ m.part a i = some b ∧ m.reg v = .ptr x ∧
      (∃ place' tag', Fits frame guest origin place' tag' after
        (m.write b i (x :: m.cells b i))) ∧
      Kept frame guest m (m.write b i (x :: m.cells b i)) := by
  unfold Check.added at passed
  cases inner : c.inner a with
  | none => simp [inner] at passed
  | some triple =>
    obtain ⟨n, list, shape⟩ := triple
    simp only [inner] at passed
    obtain ⟨known_n, alive_n, soft, node⟩ := inner_some inner
    obtain ⟨b, tb, _, target, known_b, shape_b, ⟨t0, among0, top0⟩, _⟩ := fits.node node
    have is_n : t0 = n := by simpa using among0
    subst is_n
    cases part : shape.part i with
    | none => simp [part] at passed
    | some kind =>
      cases kind with
      | own s =>
        simp only [part] at passed
        cases mine : c.mine v with
        | none => simp [mine] at passed
        | some pair =>
          obtain ⟨k, one⟩ := pair
          simp only [mine] at passed
          by_cases fine : (k != t0 && one.shape == s) = true
          · rw [if_yes fine] at passed
            cases passed
            simp only [Bool.and_eq_true, bne_iff_ne, ne_eq, beq_iff_eq] at fine
            obtain ⟨found, own⟩ := mine_some mine
            obtain ⟨_, known_k, alive_k⟩ := owner_some found
            obtain ⟨both, kept⟩ := fits.pushed (i := i) known_n alive_n soft known_b top0
              (shape_b ▸ part) known_k alive_k own fine.2 fine.1
            exact ⟨b, place k, target, part_of_target target (fits.room known_b (shape_b ▸ part)),
              (fits.target found).1, ⟨_, _, both⟩, kept⟩
          · rw [if_no fine] at passed
            cases passed
      | look s =>
        simp only [part] at passed
        cases seen : c.node v with
        | none => simp [seen] at passed
        | some pair =>
          obtain ⟨tops, t⟩ := pair
          simp only [seen] at passed
          by_cases fine : (t == s) = true
          · rw [if_yes fine] at passed
            cases passed
            have same : t = s := by simpa using fine
            obtain ⟨x, tx, value, _, known_x, shape_x, top_x, living⟩ := fits.node seen
            obtain ⟨both, kept⟩ := fits.looked (i := i) (tops := tops) known_n alive_n soft
              known_b top0 (shape_b ▸ part) (fun _ => ⟨tx, known_x, shape_x.trans same, top_x⟩)
              (fun t at_t => by
                obtain ⟨root, known, _⟩ := living t at_t
                exact fits.known_lt known)
              (fits.tag_low known_x)
            exact ⟨b, x, target, part_of_target target (fits.room known_b (shape_b ▸ part)),
              value, ⟨_, _, both⟩, kept⟩
          · rw [if_no fine] at passed
            cases passed

/-- One act: if the check lets it pass, the machine makes no memory error on it, whatever
the luck, and the check describes the machine after it. -/
theorem step_fits (fits : Fits frame guest origin place tag c m) {after : Check} (luck : Luck)
    (a : Act) (passed : c.step a = some after) :
    (m.step luck a).Fits frame guest origin after m := by
  have calm : ∀ {r : Nat} {s : Seen} {v : Val}, Agrees place tag c s v →
      (Step.next (m.set r v)).Fits frame guest origin (c.set r s) m :=
    fun agree => ⟨⟨_, _, fits.set _ agree⟩,
      ⟨Nat.le_refl _, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
        fun _ _ _ _ _ _ => ⟨rfl, rfl⟩⟩⟩
  have still : (Step.next m).Fits frame guest origin c m :=
    ⟨⟨_, _, fits⟩, Kept.same frame guest m⟩
  cases a with
  | make r shape =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    obtain ⟨both, kept⟩ := fits.grown r shape (List.range shape.width) 0 shape.width
      (fun wrong => absurd rfl wrong) (fun _ _ => Or.inr rfl) (Nat.le_refl _)
    exact ⟨⟨_, _, both⟩, kept⟩
  | made r =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    obtain ⟨both, kept⟩ := fits.grown r (.list .leaf) [] luck.count 1 (fun _ => rfl)
      (fun _ wrong => nomatch wrong) (Nat.le_refl _)
    exact ⟨⟨_, _, both⟩, kept⟩
  | copy r s =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    exact calm (fits.regs s)
  | clear r =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    exact calm rfl
  | mark r =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    exact calm rfl
  | read r =>
    unfold Check.step at passed
    cases node : c.node r with
    | none => simp [node] at passed
    | some pair =>
      simp only [node, Option.some.injEq] at passed
      subst passed
      obtain ⟨x, _, _, target, _⟩ := fits.node node
      simp only [Machine.step, target]
      exact still
  | peek r =>
    unfold Check.step at passed
    have agree := fits.regs r
    have by_node : ∀ {pair : List Nat × Shape}, c.node r = some pair →
        (m.step luck (.peek r)).Fits frame guest origin c m := by
      intro pair node
      obtain ⟨tops, s⟩ := pair
      obtain ⟨x, tx, value, _, known_x, _⟩ := fits.node node
      simp only [Machine.step, value, (fits.tops x tx known_x).1, ite_true]
      exact still
    cases seen : c.seen r with
    | null =>
      simp only [seen, Option.some.injEq] at passed
      subst passed
      rw [seen] at agree
      have value : m.reg r = .null := agree
      simp only [Machine.step, value]
      exact still
    | plain =>
      simp only [seen, Option.some.injEq] at passed
      subst passed
      rw [seen] at agree
      have value : m.reg r = .plain := agree
      simp only [Machine.step, value]
      exact still
    | root n =>
      simp only [seen] at passed
      cases node : c.node r with
      | none => simp [node] at passed
      | some pair =>
        simp only [node, Option.some.injEq] at passed
        subst passed
        exact by_node node
    | item tops s =>
      simp only [seen] at passed
      cases node : c.node r with
      | none => simp [node] at passed
      | some pair =>
        simp only [node, Option.some.injEq] at passed
        subst passed
        exact by_node node
    | loose tops s =>
      simp only [seen] at passed
      by_cases all : tops.all c.live = true
      · rw [if_yes all] at passed
        cases passed
        rw [seen] at agree
        obtain ⟨_, either⟩ := agree
        rcases either with nothing | ⟨x, value, inside⟩
        · simp only [Machine.step, nothing]
          exact still
        · obtain ⟨tx, known_x, _⟩ :=
            inside fun t among => live_iff.mp (List.all_eq_true.mp all t among)
          simp only [Machine.step, value, (fits.tops x tx known_x).1, ite_true]
          exact still
      · rw [if_no all] at passed
        cases passed
    | gone =>
      simp only [seen] at passed
      cases node : c.node r with
      | none => simp [node] at passed
      | some pair =>
        simp only [node, Option.some.injEq] at passed
        subst passed
        exact by_node node
  | readAll a i =>
    unfold Check.step at passed
    cases reach : c.reach a i with
    | none => simp [reach] at passed
    | some pair =>
      simp only [reach, Option.some.injEq] at passed
      subst passed
      obtain ⟨b, _, part, _, items⟩ := fits.reach reach
      have all : (m.cells b i).all m.alive = true :=
        List.all_eq_true.mpr fun y inside => (items y inside).1
      simp only [Machine.step, part, all, ite_true]
      exact still
  | item r a i =>
    unfold Check.step at passed
    cases reach : c.reach a i with
    | none => simp [reach] at passed
    | some pair =>
      obtain ⟨tops, s⟩ := pair
      simp only [reach, Option.some.injEq] at passed
      subst passed
      obtain ⟨b, _, part, low, items⟩ := fits.reach reach
      simp only [Machine.step, part]
      cases picked : (m.cells b i)[luck.index]? with
      | none => trivial
      | some x =>
        exact calm ⟨low, x, rfl, (items x (List.mem_of_getElem? picked)).2⟩
  | field r a i =>
    unfold Check.step at passed
    cases reach : c.reach a i with
    | none => simp [reach] at passed
    | some pair =>
      obtain ⟨tops, s⟩ := pair
      simp only [reach, Option.some.injEq] at passed
      subst passed
      obtain ⟨b, _, part, low, items⟩ := fits.reach reach
      simp only [Machine.step, part]
      cases cells : m.cells b i with
      | nil => exact calm ⟨low, Or.inl rfl⟩
      | cons x rest =>
        exact calm ⟨low, Or.inr ⟨x, rfl, (items x (by rw [cells]; exact List.mem_cons_self)).2⟩⟩
  | push a i v =>
    obtain ⟨b, x, _, part, value, both, kept⟩ :=
      added_fits fits (show c.added a i v = some after from passed)
    simp only [Machine.step, part, value]
    exact ⟨both, kept⟩
  | store a i v =>
    unfold Check.step at passed
    cases owner : c.owner a with
    | none => simp [owner] at passed
    | some pair =>
      obtain ⟨n, root⟩ := pair
      simp only [owner] at passed
      by_cases fine : (!root.frozen && root.empty.contains i &&
          (root.shape.part i).isSome) = true
      · rw [if_yes fine] at passed
        simp only [Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem,
          decide_eq_true_eq] at fine
        obtain ⟨_, known, alive⟩ := owner_some owner
        have target := (fits.target owner).2
        have hollow : m.cells (place n) i = [] := fits.empties n root known alive i fine.1.2
        obtain ⟨kind, is_part⟩ := Option.isSome_iff_exists.mp fine.2
        have part := part_of_target target
          (fits.room (fits.roots n root known alive) is_part)
        have by_added : c.added a i v = some after →
            (m.step luck (.store a i v)).Fits frame guest origin after m := by
          intro added
          obtain ⟨b, x, target', _, value, both, kept⟩ := added_fits fits added
          rw [target] at target'
          cases target'
          rw [hollow] at both kept
          simp only [Machine.step, part, value]
          exact ⟨both, kept⟩
        have agree := fits.regs v
        cases seen : c.seen v with
        | null =>
          simp only [seen, Option.some.injEq] at passed
          subst passed
          rw [seen] at agree
          have value : m.reg v = .null := agree
          simp only [Machine.step, part, value]
          rw [write_same hollow]
          exact still
        | plain => exact by_added (by simpa [seen] using passed)
        | root k => exact by_added (by simpa [seen] using passed)
        | item tops s => exact by_added (by simpa [seen] using passed)
        | loose tops s => exact by_added (by simpa [seen] using passed)
        | gone => exact by_added (by simpa [seen] using passed)
      · rw [if_no fine] at passed
        cases passed
  | take r a i =>
    unfold Check.step at passed
    cases inner : c.inner a with
    | none => simp [inner] at passed
    | some triple =>
      obtain ⟨n, list, shape⟩ := triple
      simp only [inner] at passed
      obtain ⟨known_n, alive_n, soft, node⟩ := inner_some inner
      obtain ⟨b, tb, _, target, known_b, shape_b, ⟨t0, among0, top0⟩, _⟩ := fits.node node
      have is_n : t0 = n := by simpa using among0
      subst is_n
      cases part : shape.part i with
      | none => simp [part] at passed
      | some kind =>
        have room := part_of_target target (fits.room known_b (shape_b ▸ part))
        simp only [Machine.step, room]
        cases picked : (m.cells b i)[luck.index % (m.cells b i).length]? with
        | none => trivial
        | some x =>
          have inside_x : x ∈ m.cells b i := List.mem_of_getElem? picked
          cases kind with
          | own s =>
            simp only [part, Option.some.injEq] at passed
            subst passed
            obtain ⟨both, kept⟩ := fits.taken r known_n soft known_b top0 (shape_b ▸ part)
              inside_x
            exact ⟨⟨_, _, both⟩, kept⟩
          | look s =>
            simp only [part] at passed
            obtain ⟨both, kept⟩ := fits.unlooked (items := (m.cells b i).erase x) known_n soft
              known_b top0 (shape_b ▸ part) (fun y inside => List.mem_of_mem_erase inside)
            have reach : c.reach a i = (c.views [t0]).map fun srcs => (srcs, s) := by
              simp [Check.reach, node, part]
            have kept_set : ∀ (v : Val), Kept frame guest m
                ((m.write b i ((m.cells b i).erase x)).set r v) :=
              fun _ => ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.still⟩
            cases views : c.views [t0] with
            | none =>
              simp only [views, Option.some.injEq] at passed
              subst passed
              exact ⟨⟨_, _, both.set r (s := .gone) trivial⟩, kept_set _⟩
            | some srcs =>
              simp only [views, Option.some.injEq] at passed
              subst passed
              rw [views] at reach
              obtain ⟨b', value', part', low, items⟩ := fits.reach reach
              rw [room] at part'
              cases part'
              exact ⟨⟨_, _, both.set r (s := .item srcs s)
                ⟨low, x, rfl, (items x inside_x).2⟩⟩, kept_set _⟩
  | drop a shape =>
    unfold Check.step at passed
    cases mine : c.mine a with
    | none => simp [mine] at passed
    | some pair =>
      obtain ⟨n, root⟩ := pair
      simp only [mine] at passed
      by_cases fine : (root.shape == shape) = true
      · rw [if_yes fine] at passed
        cases passed
        have same : root.shape = shape := by simpa using fine
        obtain ⟨found, own⟩ := mine_some mine
        obtain ⟨_, known, alive⟩ := owner_some found
        obtain ⟨freed, done, freed_is⟩ := fits.drops known alive
        obtain ⟨both, kept⟩ := fits.dead known alive own freed_is
        simp only [Machine.step, (fits.target found).2, ← same, done]
        exact ⟨⟨_, _, both⟩, kept⟩
      · rw [if_no fine] at passed
        cases passed
  | dropIf a shape =>
    have agree := fits.regs a
    have by_mine : c.step (.drop a shape) = some after →
        (m.step luck (.dropIf a shape)).Fits frame guest origin after m := by
      intro passed
      unfold Check.step at passed
      cases mine : c.mine a with
      | none => simp [mine] at passed
      | some pair =>
        obtain ⟨n, root⟩ := pair
        simp only [mine] at passed
        by_cases fine : (root.shape == shape) = true
        · rw [if_yes fine] at passed
          cases passed
          have same : root.shape = shape := by simpa using fine
          obtain ⟨found, own⟩ := mine_some mine
          obtain ⟨_, known, alive⟩ := owner_some found
          obtain ⟨freed, done, freed_is⟩ := fits.drops known alive
          obtain ⟨both, kept⟩ := fits.dead known alive own freed_is
          simp only [Machine.step, (fits.target found).1, ← same, done]
          exact ⟨⟨_, _, both⟩, kept⟩
        · rw [if_no fine] at passed
          cases passed
    cases seen : c.seen a with
    | null =>
      simp only [Check.step, seen, Option.some.injEq] at passed
      subst passed
      rw [seen] at agree
      have value : m.reg a = .null := agree
      simp only [Machine.step, value]
      exact still
    | plain => exact by_mine (by rw [← passed]; simp only [Check.step, seen])
    | root k => exact by_mine (by rw [← passed]; simp only [Check.step, seen])
    | item tops s => exact by_mine (by rw [← passed]; simp only [Check.step, seen])
    | loose tops s => exact by_mine (by rw [← passed]; simp only [Check.step, seen])
    | gone => exact by_mine (by rw [← passed]; simp only [Check.step, seen])
  | change a =>
    unfold Check.step at passed
    cases softA : c.soft a with
    | none => simp [softA] at passed
    | some pair =>
      obtain ⟨n, root⟩ := pair
      simp only [softA] at passed
      obtain ⟨found, soft⟩ := soft_some softA
      obtain ⟨_, known, alive⟩ := owner_some found
      by_cases fine : (root.shape == Shape.list .leaf) = true
      · rw [if_yes fine] at passed
        cases passed
        have shape : root.shape = .list .leaf := by simpa using fine
        have top_tag := fits.roots n root known alive
        obtain ⟨nodup, kids⟩ := fits.down (place n) _ 0 .leaf top_tag (by rw [shape]; rfl)
        have freed := free_all_plain ((m.cells (place n) 0).filter luck.goes) m.alive
          (nodup.filter _) (by
            intro x inside
            exact (fits.tops x _ (kids x (List.mem_filter.mp inside).1)).1)
        obtain ⟨both, kept⟩ := fits.changed known alive soft shape luck.goes luck.count
        simp only [Machine.step, (fits.target found).2, freed]
        exact ⟨⟨_, _, both⟩, kept⟩
      · rw [if_no fine] at passed
        cases passed

/-- When every root is freed but what was lent, every alive block that is not of the frame
is a part of a value the function was lent. -/
theorem Fits.settled (fits : Fits frame guest origin place tag c m)
    (settled : c.settled = true) :
    ∀ x, m.alive x = true → ¬frame x →
      ∃ t n root, tag x = some t ∧ c.root n = some root ∧ place n = t.top ∧
        root.lent = true := by
  intro x alive unframed
  obtain ⟨t, known⟩ := fits.owned x alive unframed
  obtain ⟨n, root, found, live, here⟩ := fits.top known
  refine ⟨t, n, root, known, found, here, ?_⟩
  have low := fits.known_lt found
  have one := List.all_eq_true.mp settled n (List.mem_range.mpr low)
  simpa [found, live] using one

/-- With no frame and nothing lent, a settled state has no alive block. -/
theorem Fits.empty
    (fits : Fits (fun _ => False) (fun _ => none) (fun _ => none) place tag c m)
    (settled : c.settled = true) : ∀ x, m.alive x = false := by
  intro x
  cases alive : m.alive x with
  | false => rfl
  | true =>
    obtain ⟨t, n, root, _, found, _, lent⟩ := fits.settled settled x alive (fun framed => framed)
    obtain ⟨form, is_guest⟩ := fits.lents n root found lent
    simp at is_guest

theorem run_clean : ∀ (acts : List Act) (place : Nat → Blk) (tag : Blk → Option Tag)
    (c last : Check) (m : Machine) (luck : Nat → Luck),
    Fits (fun _ => False) (fun _ => none) (fun _ => none) place tag c m →
    c.run acts = some last → last.settled = true → (run luck acts m).Clean
  | [], place, tag, c, last, m, luck, fits, passed, settled => by
    simp only [Check.run, Option.some.injEq] at passed
    subst passed
    exact fits.empty settled
  | a :: rest, place, tag, c, last, m, luck, fits, passed, settled => by
    unfold Check.run at passed
    cases stepped : c.step a with
    | none => simp [stepped] at passed
    | some after =>
      simp only [stepped, Option.bind] at passed
      have next := step_fits fits (luck 0) a stepped
      unfold run
      cases result : m.step (luck 0) a with
      | error =>
        rw [result] at next
        exact next.elim
      | stop => trivial
      | next machine =>
        rw [result] at next
        obtain ⟨⟨moved, marks, fits_after⟩, _⟩ := next
        exact run_clean rest moved marks after last machine _ fits_after passed settled

/-- The claim: a function the ledger lets pass touches no block that is not alive, frees no
block twice and leaves no block alive, whatever its callees do within their notes. -/
theorem accepted_is_clean (acts : List Act) (accepted : accepts acts = true)
    (luck : Nat → Luck) : (run luck acts .initial).Clean := by
  unfold accepts at accepted
  cases passed : Check.initial.run acts with
  | none => simp [passed] at accepted
  | some last =>
    simp only [passed] at accepted
    exact run_clean acts _ _ .initial last .initial luck (fits_initial fun n => (n, 0)) passed
      accepted

end Tz.Ledger
