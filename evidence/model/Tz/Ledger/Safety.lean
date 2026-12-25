import Tz.Ledger.Takes
import Tz.Ledger.Locks

/-!
The proof: a function the check lets pass makes no memory error and leaves no block alive,
whatever the callees do within their notes.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- What a step of the machine must be for the check to describe it still, and for what
the function may not touch to stay as it was. -/
def Step.Fits (frame : Blk → Prop) (guest : Blk → Option Shape) (origin : Nat → Option (Blk × Shape))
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
      ∀ y ∈ m.cells b i, m.alive y = true ∧ Inside place tag c m.cells tops s y := by
  unfold Check.reach at found
  cases node : c.node a with
  | none => simp [node] at found
  | some pair =>
    obtain ⟨names, shape⟩ := pair
    simp only [node] at found
    obtain ⟨b, value, target, ⟨t0, among0, within⟩, living⟩ := fits.node node
    cases part : shape.part i with
    | none => simp [part] at found
    | some kind =>
      have room : i < m.size b :=
        Nat.lt_of_lt_of_le (Shape.part_lt part) (fits.within_alive within).2
      refine ⟨b, value, part_of_target target room, ?_⟩
      cases kind with
      | own u =>
        simp only [part, Option.some.injEq, Prod.mk.injEq] at found
        obtain ⟨same_tops, same_shape⟩ := found
        subst same_tops
        subst same_shape
        refine ⟨fun t among => ?_, fun y inside => ?_⟩
        · obtain ⟨root, known, _⟩ := living t among
          exact fits.known_lt known
        · have kid := fits.within_down within part inside
          exact ⟨(fits.within_alive kid).1, fun _ => ⟨t0, among0, kid⟩⟩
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
            obtain ⟨k, among_k, held⟩ :=
              fits.within_look within known sound part y inside sources
            refine ⟨(fits.within_alive held).1, fun _ => ⟨k, ?_, held⟩⟩
            exact List.mem_flatMap.mpr ⟨t0, among0, by rw [known]; exact among_k⟩
        · rw [if_no all] at found
          simp at found

/-- What is read through a fixed part, from a whole value or through a look held for firm,
is reached through fixed parts only. -/
theorem Fits.steady (fits : Fits frame guest origin place tag c m) {a i : Nat}
    {tops : List Nat} {s : Shape} (found : c.reach a i = some (tops, s))
    (steady : c.steady a i = true) {b x : Blk} (value : m.reg a = .ptr b)
    (inside : x ∈ m.cells b i) (live : ∀ t ∈ tops, c.Live t) :
    ∃ t ∈ tops, ∃ root, c.root t = some root ∧ Firm m.cells root.shape (place t) s x := by
  unfold Check.steady at steady
  unfold Check.reach Check.node at found
  have agree := fits.regs a
  cases seen : c.seen a with
  | null => simp [seen] at steady
  | plain => simp [seen] at steady
  | gone => simp [seen] at steady
  | loose names shape => simp [seen] at steady
  | root n =>
    simp only [seen] at steady found
    rw [seen] at agree
    cases known : c.root n with
    | none => simp [known] at steady
    | some root =>
      simp only [known] at steady found
      obtain ⟨u, part⟩ := Shape.fixed_own steady
      by_cases alive : root.alive = true
      · simp only [alive, ite_true, part, Option.some.injEq, Prod.mk.injEq] at found
        obtain ⟨tops_are, shape_is⟩ := found
        subst tops_are
        subst shape_is
        have here : b = place n := by
          have both := agree.2
          rw [value] at both
          exact Val.ptr.inj both
        subst here
        exact ⟨n, by simp, root, known, .down .self steady part inside⟩
      · simp [alive] at found
  | item names shape =>
    simp only [seen, Bool.and_eq_true] at steady found
    obtain ⟨u, part⟩ := Shape.fixed_own steady.2
    by_cases all : names.all c.live = true
    · simp only [all, ite_true, part, Option.some.injEq, Prod.mk.injEq] at found
      obtain ⟨tops_are, shape_is⟩ := found
      subst tops_are
      subst shape_is
      obtain ⟨t, among, root, known, way⟩ :=
        fits.firms a names shape b steady.1 (Or.inl seen) value live
      exact ⟨t, among, root, known, .down way steady.2 part inside⟩
    · simp [all] at found

/-- The part an address was added to holds something. -/
theorem written_some {m : Machine} {a i : Nat} {b x : Blk} (target : m.target a = some b) :
    ∀ y, (m.write b i (x :: m.cells b i)).target a = some y →
      (m.write b i (x :: m.cells b i)).cells y i ≠ [] := by
  intro y found
  have same : m.target a = some y := found
  rw [target] at same
  cases same
  simp [Machine.write]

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
    obtain ⟨b, value_b, target, ⟨t0, among0, within⟩, _⟩ := fits.node node
    have is_n : t0 = n := by simpa using among0
    subst is_n
    obtain ⟨tb, known_b, shape_b, top0⟩ := within.soft known_n soft
    -- A fixed part is filled only in a whole value: the block is the top of its value.
    have top_fill : c.fills a list shape i = true → tb.shape.fixed i = true →
        tb.level = 0 := by
      intro filled fixed
      unfold Check.fills at filled
      rw [shape_b] at fixed
      simp only [fixed, Bool.not_true, Bool.false_or] at filled
      cases seen_a : c.seen a with
      | root k =>
        have same : k = t0 := by
          unfold Check.inner at inner
          rw [seen_a] at inner
          dsimp only at inner
          cases found' : c.root k with
          | none => simp [found'] at inner
          | some other =>
            rw [found'] at inner
            dsimp only at inner
            split at inner
            · exact congrArg Prod.fst (Option.some.inj inner)
            · cases inner
        subst same
        have agree := fits.regs a
        rw [seen_a] at agree
        have here : Val.ptr (place k) = Val.ptr b := agree.2.symm.trans value_b
        cases here
        have top_tag := fits.roots k list known_n alive_n soft
        rw [known_b] at top_tag
        cases top_tag
        rfl
      | null => simp [seen_a] at filled
      | plain => simp [seen_a] at filled
      | item tops u => simp [seen_a] at filled
      | loose tops u => simp [seen_a] at filled
      | gone => simp [seen_a] at filled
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
          by_cases fine : (k != t0 && one.shape == s && c.fills a list shape i) = true
          · rw [if_yes fine] at passed
            cases passed
            simp only [Bool.and_eq_true, bne_iff_ne, ne_eq, beq_iff_eq] at fine
            obtain ⟨found, own⟩ := mine_some mine
            obtain ⟨_, known_k, alive_k⟩ := owner_some found
            obtain ⟨both, kept⟩ := fits.pushed (i := i) known_n alive_n soft known_b top0
              (shape_b ▸ part) known_k alive_k own fine.1.2 fine.1.1 (top_fill fine.2)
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
            obtain ⟨x, value, _, ⟨tx, among_x, within_x⟩, living⟩ := fits.node seen
            obtain ⟨both, kept⟩ := fits.looked (i := i) (tops := tops) known_n alive_n soft
              known_b top0 (shape_b ▸ part) (fun _ => ⟨tx, among_x, same ▸ within_x⟩)
              (fun t at_t => by
                obtain ⟨root, known, _⟩ := living t at_t
                exact fits.known_lt known)
              (fits.alive_low (fits.within_alive within_x).1)
            exact ⟨b, x, target, part_of_target target (fits.room known_b (shape_b ▸ part)),
              value, ⟨_, _, both⟩, kept⟩
          · rw [if_no fine] at passed
            cases passed

/-- What is read from a part of a block is owned by the part of the block of a root the
check says. -/
theorem Fits.way_item (fits : Fits frame guest origin place tag c m) {a i n j : Nat}
    {tops : List Nat} {s : Shape} (reach : c.reach a i = some (tops, s))
    (way : c.wayAt a i = some (n, j)) {b x : Blk} (value_a : m.reg a = .ptr b)
    (inside : x ∈ m.cells b i) :
    n < c.next ∧ ∀ root, c.root n = some root → root.alive = true →
      root.frozen = false ∧ Below m.cells root.shape (place n) j x := by
  unfold Check.wayAt at way
  cases seen : c.seen a with
  | root k =>
    simp only [seen] at way
    cases known : c.root k with
    | none => simp [known] at way
    | some one =>
      simp only [known] at way
      have agree := fits.regs a
      rw [seen] at agree
      cases part : one.shape.part i with
      | none => simp [part] at way
      | some kind =>
        cases kind with
        | look u => simp [part] at way
        | own u =>
          simp only [part] at way
          cases frozen : one.frozen with
          | true => simp [frozen] at way
          | false =>
            simp only [frozen, Bool.false_eq_true, ite_false] at way
            cases way
            refine ⟨agree.1, fun root found _ => ?_⟩
            rw [known] at found
            cases found
            have here : b = place n := by
              have value := agree.2
              rw [value_a] at value
              cases value
              rfl
            rw [here] at inside
            exact ⟨frozen, u, x, u, part, inside, .self⟩
  | item names shape =>
    simp only [seen] at way
    cases part : shape.part i with
    | none => simp [part] at way
    | some kind =>
      cases kind with
      | look u => simp [part] at way
      | own u =>
        simp only [part] at way
        obtain ⟨noted, one, known, soft⟩ := softWay_some way
        refine ⟨fits.notes.low_way a n j noted, fun root found alive => ?_⟩
        rw [known] at found
        cases found
        refine ⟨soft, ?_⟩
        have below := fits.notes.ways a n j b one noted value_a known alive
        have node : ∃ names', c.node a = some (names', shape) := by
          unfold Check.reach at reach
          cases node : c.node a with
          | none => simp [node] at reach
          | some pair =>
            unfold Check.node at node
            simp only [seen] at node
            split at node
            · cases node
              exact ⟨_, rfl⟩
            · cases node
        obtain ⟨names', node⟩ := node
        obtain ⟨b', value', _, ⟨t, _, within⟩, _⟩ := fits.node node
        have here : b' = b := by
          rw [value_a] at value'
          cases value'
          rfl
        rw [here] at within
        obtain ⟨u0, z, s0, part0, inside0, above⟩ := below
        have same := fits.one_shape within known alive soft
          (Under.trans (.down .self part0 inside0) above)
        subst same
        exact ⟨u0, z, u, part0, inside0, .down above part inside⟩
  | _ => simp [seen] at way

theorem Fits.way_low (fits : Fits frame guest origin place tag c m) {a i n j : Nat}
    (way : c.wayAt a i = some (n, j)) : n < c.next := by
  unfold Check.wayAt at way
  cases seen : c.seen a with
  | root k =>
    simp only [seen] at way
    split at way
    · split at way
      · split at way
        · cases way
        · cases way
          exact fits.known_lt (by assumption)
      · cases way
    · cases way
  | item names shape =>
    simp only [seen] at way
    split at way
    · exact fits.notes.low_way a n j (softWay_some way).1
    · cases way
  | _ => simp [seen] at way

theorem cameAt_some {c : Check} {a i n j : Nat} (came : c.cameAt a i = some (n, j)) :
    j = i ∧ ∃ root, c.owner a = some (n, root) := by
  unfold Check.cameAt at came
  cases owner : c.owner a with
  | none => simp [owner] at came
  | some pair =>
    obtain ⟨k, root⟩ := pair
    simp only [owner] at came
    cases came
    exact ⟨rfl, root, rfl⟩

/-- What is owned by another part of the block of the root than the block that is taken out
is not under that block. -/
theorem Fits.side_out (fits : Fits frame guest origin place tag c m) {n a i q : Nat}
    {list : Root} (known_n : c.root n = some list) (alive_n : list.alive = true)
    (soft : list.frozen = false) {tops : List Nat} {s : Shape}
    (reach : c.reach a i = some (tops, s)) {b x : Blk} (value_a : m.reg a = .ptr b)
    (inside : x ∈ m.cells b i) {tx : Tag} (known_x : tag x = some tx) (shape_x : tx.shape = s)
    (apart : parted n (c.wayAt a i) (c.note q).way = true) :
    ∀ y, m.reg q = .ptr y → ¬∃ t, Under m.cells s x t y := by
  intro y value ⟨t, under⟩
  obtain ⟨j, k, first, second, differ⟩ := parted_some apart
  have way_x := ((fits.way_item reach first value_a inside).2 list known_n alive_n).2
  rw [← shape_x] at under
  exact differ (fits.one_way known_n alive_n soft
    (way_x.deeper fits known_n alive_n soft known_x under)
    (fits.notes.ways q n k y list second value known_n alive_n))

/-- A part that is spared is not the part something is taken out of. -/
theorem Fits.spare_out (fits : Fits frame guest origin place tag c m) {n a i j : Nat}
    {list : Root} (known_n : c.root n = some list) (alive_n : list.alive = true)
    (soft : list.frozen = false) {b : Blk} (value_a : m.reg a = .ptr b)
    (spared : c.spared n a i j = true) : ¬(place n = b ∧ j = i) := by
  intro ⟨here, same⟩
  unfold Check.spared at spared
  cases seen : c.seen a with
  | root k =>
    simp only [seen, bne_iff_ne] at spared
    exact spared same.symm
  | item names shape =>
    simp only [seen] at spared
    obtain ⟨k, way⟩ := within_some spared
    exact fits.below_deep known_n alive_n soft
      (fits.notes.ways a n k b list way value_a known_n alive_n) here.symm
  | _ => simp [seen] at spared

/-- One act: if the check lets it pass, the machine makes no memory error on it, whatever
the luck, and the check describes the machine after it. -/
theorem step_fits (fits : Fits frame guest origin place tag c m) {after : Check} (luck : Luck)
    (a : Act) (passed : c.step a = some after) :
    (m.step luck a).Fits frame guest origin after m := by
  have calm : ∀ {r : Nat} {s : Seen} {v : Val}, Agrees place tag c m.cells s v →
      (Step.next (m.set r v)).Fits frame guest origin (c.set r s) m :=
    fun agree => ⟨⟨_, _, fits.set _ agree⟩,
      ⟨Nat.le_refl _, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
        fun _ _ _ _ _ _ _ _ _ inside => inside, fun _ _ _ => rfl⟩⟩
  have calmed : ∀ {r : Nat} {s : Seen} {v : Val} (bit : Bool),
      Agrees place tag c m.cells s v →
      (bit = true → FirmAt place (c.set r s) (m.set r v) r) →
      (Step.next (m.set r v)).Fits frame guest origin ((c.set r s).noted r bit) m :=
    fun bit agree firm => ⟨⟨_, _, (fits.set _ agree).noted _ bit firm⟩,
      ⟨Nat.le_refl _, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
        fun _ _ _ _ _ _ _ _ _ inside => inside, fun _ _ _ => rfl⟩⟩
  -- A register that gets what a part of a block holds, with what is noted of it.
  have marked : ∀ {r : Nat} {s : Seen} {v : Val} {note : Note} (bit : Bool),
      Agrees place tag c m.cells s v →
      (bit = true → FirmAt place (c.set r s) (m.set r v) r) →
      NoteAt place c { m with reg := fun _ => v } r note →
      (Step.next (m.set r v)).Fits frame guest origin
        (((c.set r s).noted r bit).remarked r note) m := by
    intro r s v note bit agree firm at_r
    have value : (m.set r v).reg r = v := if_yes rfl
    refine ⟨⟨_, _, ((fits.set _ agree).noted _ bit firm).remarked r
      ⟨at_r.low_way, at_r.low_came, ?_, ?_⟩⟩,
      ⟨Nat.le_refl _, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
        fun _ _ _ _ _ _ _ _ _ inside => inside, fun _ _ _ => rfl⟩⟩
    · intro n i x root way is
      rw [value] at is
      exact at_r.way n i x root way is
    · intro n i root came is
      rw [value] at is
      exact at_r.came n i root came is
  have still : (Step.next m).Fits frame guest origin c m :=
    ⟨⟨_, _, fits⟩, Kept.same frame guest m⟩
  cases a with
  | make r shape =>
    simp only [Check.step] at passed
    by_cases classes : shape.choice = true
    · rw [if_yes classes] at passed
      cases passed
    · rw [if_no classes] at passed
      simp only [Option.some.injEq] at passed
      subst passed
      obtain ⟨both, kept⟩ := fits.grown r shape (List.range shape.width) 0 shape.width
        (fun wrong => absurd rfl wrong) (fun _ _ => Or.inr rfl) (Nat.le_refl _)
        (by simpa using classes)
      exact ⟨⟨_, _, both⟩, kept⟩
  | made r =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    obtain ⟨both, kept⟩ := fits.grown r (.list .leaf) [] luck.count 1 (fun _ => rfl)
      (fun _ wrong => nomatch wrong) (Nat.le_refl _) Shape.list_plain
    exact ⟨⟨_, _, both⟩, kept⟩
  | copy r s =>
    simp only [Check.step, Option.some.injEq] at passed
    subst passed
    refine marked (c.firm s) (fits.regs s) ?_
      ⟨fun n i => fits.notes.low_way s n i, fun n i => fits.notes.low_came s n i,
        fun n i x root => fits.notes.ways s n i x root,
        fun n i root => fits.notes.cames s n i root⟩
    intro on tops u x seen value live
    have seen_s : c.seen s = .item tops u ∨ c.seen s = .loose tops u := by
      simpa [Check.set] using seen
    have value_s : m.reg s = .ptr x := by simpa [Machine.set] using value
    exact fits.firms s tops u x on seen_s value_s live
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
      obtain ⟨x, _, target, _⟩ := fits.node node
      simp only [Machine.step, target]
      exact still
  | peek r =>
    unfold Check.step at passed
    have agree := fits.regs r
    have by_node : ∀ {pair : List Nat × Shape}, c.node r = some pair →
        (m.step luck (.peek r)).Fits frame guest origin c m := by
      intro pair node
      obtain ⟨tops, s⟩ := pair
      obtain ⟨x, value, _, ⟨_, _, within⟩, _⟩ := fits.node node
      simp only [Machine.step, value, (fits.within_alive within).1, ite_true]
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
        · obtain ⟨_, _, within⟩ :=
            inside fun t among => live_iff.mp (List.all_eq_true.mp all t among)
          simp only [Machine.step, value, (fits.within_alive within).1, ite_true]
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
      obtain ⟨b, value_a, part, low, items⟩ := fits.reach reach
      simp only [Machine.step, part]
      cases picked : (m.cells b i)[luck.index]? with
      | none => trivial
      | some x =>
        have inside_x := List.mem_of_getElem? picked
        refine marked (c.steady a i) ⟨low, x, rfl, (items x inside_x).2⟩ ?_
          ⟨fun n j way => (fits.way_item reach way value_a inside_x).1,
            fun n j came => (by cases came), fun n j y root way value known alive => (by
              cases value
              exact ((fits.way_item reach way value_a inside_x).2 root known alive).2),
            fun n j root came => (by cases came)⟩
        intro on tops' u x' seen value live
        have same : Seen.item tops s = .item tops' u := by
          simpa [Check.set] using seen
        cases same
        have here : x = x' := by simpa [Machine.set] using value
        subst here
        exact fits.steady reach on value_a (List.mem_of_getElem? picked) live
  | field r a i =>
    unfold Check.step at passed
    by_cases empty : c.bare a i = true
    case pos =>
      simp only [empty, ite_true, Option.some.injEq] at passed
      subst passed
      unfold Check.bare at empty
      cases owner : c.owner a with
      | none => simp [owner] at empty
      | some pair =>
        obtain ⟨n, root⟩ := pair
        simp only [owner, Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem,
          decide_eq_true_eq] at empty
        obtain ⟨_, known, alive⟩ := owner_some owner
        have target := (fits.target owner).2
        have hollow : m.cells (place n) i = [] :=
          fits.empties n root known alive empty.1.1 i empty.1.2
        obtain ⟨kind, is_part⟩ := Option.isSome_iff_exists.mp empty.2
        have part := part_of_target target
          (fits.room (fits.roots n root known alive empty.1.1) is_part)
        simp only [Machine.step, part, hollow]
        exact calm rfl
    have no_empty : c.bare a i = false := by simpa using empty
    simp only [no_empty] at passed
    cases reach : c.reach a i with
    | none => simp [reach] at passed
    | some pair =>
      obtain ⟨tops, s⟩ := pair
      simp only [reach, Bool.false_eq_true, ite_false, Option.some.injEq] at passed
      subst passed
      obtain ⟨b, value_a, part, low, items⟩ := fits.reach reach
      simp only [Machine.step, part]
      -- A register that points at a whole value points at the block of its root.
      have at_root : ∀ {n : Nat} {root : Root}, c.owner a = some (n, root) → b = place n := by
        intro n root owner
        have value := (fits.target owner).1
        rw [value_a] at value
        cases value
        rfl
      have low_came : ∀ n j, c.cameAt a i = some (n, j) → n < c.next := by
        intro n j came
        obtain ⟨_, root, owner⟩ := cameAt_some came
        exact fits.known_lt (owner_some owner).2.1
      cases cells : m.cells b i with
      | nil =>
        have dry : c.brims a i = false := by
          cases full : c.brims a i with
          | false => rfl
          | true =>
            exfalso
            unfold Check.brims at full
            cases owner : c.owner a with
            | none => simp [owner] at full
            | some pair =>
              obtain ⟨n, root⟩ := pair
              simp only [owner, List.contains_eq_mem, decide_eq_true_eq] at full
              obtain ⟨_, known, alive⟩ := owner_some owner
              refine fits.notes.fulls n root i known alive full ?_
              rw [← at_root owner]
              exact cells
        rw [dry]
        refine marked (c.steady a i) ⟨low, Or.inl rfl⟩ ?_
          ⟨fun n j way => ?_, low_came, fun n j y root way value => (by cases value),
            fun n j root came value => absurd rfl value⟩
        · intro on tops' u x' seen value live
          simp [Machine.set] at value
        · exact fits.way_low way
      | cons x rest =>
        have inside_x : x ∈ m.cells b i := by rw [cells]; exact List.mem_cons_self
        have either : Agrees place tag c m.cells
            (if c.brims a i then .item tops s else .loose tops s) (.ptr x) := by
          by_cases full : c.brims a i = true
          · rw [if_yes full]
            exact ⟨low, x, rfl, (items x inside_x).2⟩
          · rw [if_no full]
            exact ⟨low, Or.inr ⟨x, rfl, (items x inside_x).2⟩⟩
        refine marked (c.steady a i) either ?_
          ⟨fun n j way => (fits.way_item reach way value_a inside_x).1, low_came,
            fun n j y root way value known alive => (by
              cases value
              exact ((fits.way_item reach way value_a inside_x).2 root known alive).2),
            fun n j root came _ _ _ => (by
              obtain ⟨same, root', owner⟩ := cameAt_some came
              rw [same, ← at_root owner, cells]
              exact List.cons_ne_nil _ _)⟩
        intro on tops' u x' seen value live
        have same : tops = tops' ∧ s = u := by
          by_cases full : c.brims a i = true
          · simpa [Check.set, full] using seen
          · simpa [Check.set, full] using seen
        obtain ⟨same_tops, same_shape⟩ := same
        subst same_tops
        subst same_shape
        have here : x = x' := by simpa [Machine.set] using value
        subst here
        exact fits.steady reach on value_a inside_x live
  | push a i v =>
    obtain ⟨now, added, is⟩ := Option.map_eq_some_iff.mp
      (show (c.added a i v).map (·.brim a i) = some after from passed)
    obtain ⟨b, x, target, part, value, ⟨place', tag', both⟩, kept⟩ := added_fits fits added
    simp only [Machine.step, part, value]
    subst is
    exact ⟨⟨place', tag', both.brim (written_some target)⟩, kept⟩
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
        have hollow : m.cells (place n) i = [] :=
          fits.empties n root known alive fine.1.1 i fine.1.2
        obtain ⟨kind, is_part⟩ := Option.isSome_iff_exists.mp fine.2
        have part := part_of_target target
          (fits.room (fits.roots n root known alive fine.1.1) is_part)
        have by_added : (c.added a i v).map (·.brim a i) = some after →
            (m.step luck (.store a i v)).Fits frame guest origin after m := by
          intro passed
          obtain ⟨now, added, is⟩ := Option.map_eq_some_iff.mp passed
          obtain ⟨b, x, target', _, value, ⟨place', tag', both⟩, kept⟩ := added_fits fits added
          have full := both.brim (written_some target')
          rw [target] at target'
          cases target'
          rw [hollow] at full kept
          simp only [Machine.step, part, value]
          subst is
          exact ⟨⟨place', tag', full⟩, kept⟩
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
      obtain ⟨b, _, target, ⟨t0, among0, within⟩, _⟩ := fits.node node
      have is_n : t0 = n := by simpa using among0
      subst is_n
      obtain ⟨tb, known_b, shape_b, top0⟩ := within.soft known_n soft
      cases part : shape.part i with
      | none => simp [part] at passed
      | some kind =>
        have room := part_of_target target (fits.room known_b (shape_b ▸ part))
        have value_a : m.reg a = .ptr b := by
          obtain ⟨b', value, target', _⟩ := fits.node node
          rw [target] at target'
          cases target'
          exact value
        have spare : ∀ j, c.spared t0 a i j = true → ¬(place t0 = b ∧ j = i) :=
          fun j => fits.spare_out known_n alive_n soft value_a
        simp only [Machine.step, room]
        cases picked : (m.cells b i)[luck.index % (m.cells b i).length]? with
        | none => trivial
        | some x =>
          have inside_x : x ∈ m.cells b i := List.mem_of_getElem? picked
          cases kind with
          | own s =>
            simp only [part] at passed
            have reach : c.reach a i = some ([t0], s) := by
              simp [Check.reach, node, part]
            have known_x := (fits.down b tb i s known_b (shape_b ▸ part)).2 x inside_x
            have aside : ∀ q, c.beside t0 a i q = true → ∀ y,
                m.reg q = .ptr y → ¬∃ t, Under m.cells s x t y := by
              intro q on y value
              unfold Check.beside at on
              simp only [Bool.or_eq_true, beq_iff_eq] at on
              rcases on with same | side
              · subst same
                rw [value_a] at value
                cases value
                intro ⟨t, under⟩
                obtain ⟨tz, found, _, _, deeper, _⟩ := fits.forest.under known_x under
                rw [known_b] at found
                cases found
                simp only at deeper
                omega
              · exact fits.side_out known_n alive_n soft reach value_a inside_x known_x rfl side
                  y value
            by_cases class_part : shape.picked i = true
            · rw [if_yes class_part] at passed
              cases passed
            rw [if_no class_part] at passed
            have plain : tb.shape.picked i = false := by
              rw [shape_b]
              simpa using class_part
            by_cases fixed : shape.fixed i = true
            · rw [if_yes fixed] at passed
              by_cases lent_n : list.lent = true
              · rw [if_yes lent_n] at passed
                cases passed
              · rw [if_no lent_n] at passed
                simp only [Option.some.injEq] at passed
                subst passed
                obtain ⟨both, kept⟩ := fits.taken r known_n soft known_b top0 (shape_b ▸ part)
                  inside_x (c.beside t0 a i) (c.spared t0 a i) (c.beside t0 a i)
                  (fun q on => Or.inr (aside q on)) spare aside
                  (fun lent => absurd lent lent_n) plain
                exact ⟨⟨_, _, both⟩, kept⟩
            · rw [if_no fixed] at passed
              simp only [Option.some.injEq] at passed
              subst passed
              have loose : tb.shape.fixed i = false := by
                rw [shape_b]
                simpa using fixed
              have wayward : ∀ q, c.wayward s t0 a i q = true → ∀ y,
                  m.reg q = .ptr y → ¬∃ t, Under m.cells s x t y := by
                intro q on y value
                unfold Check.wayward at on
                simp only [Bool.or_eq_true, Bool.and_eq_true] at on
                rcases on with ⟨far, lively⟩ | side
                · exact fits.apart_out known_x rfl far lively value
                · exact aside q side y value
              obtain ⟨both, kept⟩ := fits.taken r known_n soft known_b top0 (shape_b ▸ part)
                inside_x (fun q => c.firm q || c.apart s q || c.beside t0 a i q)
                (c.spared t0 a i) (c.wayward s t0 a i)
                (fun q on => (by
                  simp only [Bool.or_eq_true] at on
                  rcases on with near | side
                  · exact Or.inl ⟨loose, near⟩
                  · exact Or.inr (aside q side))) spare wayward (fun _ => loose) plain
              exact ⟨⟨_, _, both⟩, kept⟩
          | look s =>
            simp only [part] at passed
            obtain ⟨list', known', is'⟩ := drained_known (spares := c.spared t0 a i) (n := t0)
              known_n
            obtain ⟨was, old, _, spared⟩ := drained_root known'
            obtain ⟨both, kept⟩ := (fits.drained t0 (c.spared t0 a i)).unlooked
              (items := (m.cells b i).erase x) known' (by rw [is']; exact soft)
              known_b top0 (shape_b ▸ part) (fun y inside => List.mem_of_mem_erase inside)
              (fun j inside => spare j ((spared j inside).2 rfl))
              (fun q j came => spare j (by simpa using (Note.came_left came).2))
            have reach : c.reach a i = (c.views [t0]).map fun srcs => (srcs, s) := by
              simp [Check.reach, node, part]
            have kept_set : ∀ (v : Val), Kept frame guest m
                ((m.write b i ((m.cells b i).erase x)).set r v) :=
              fun _ => ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩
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
                ⟨low, x, rfl, (fits.drained t0 (c.spared t0 a i)).inside_kept kept
                  (fits.drained_inside (items x inside_x).2)⟩⟩, kept_set _⟩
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
        rcases fits.drops luck.deep known alive (fits.soft_of_own known own) with
          deep | ⟨freed, done, freed_is⟩
        · simp only [Machine.step, (fits.target found).2, ← same, deep]
          trivial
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
          rcases fits.drops luck.deep known alive (fits.soft_of_own known own) with
            deep | ⟨freed, done, freed_is⟩
          · simp only [Machine.step, (fits.target found).1, ← same, deep]
            trivial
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
        have top_tag := fits.roots n root known alive soft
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
  | lock a shape =>
    unfold Check.step at passed
    cases mine : c.mine a with
    | none => simp [mine] at passed
    | some pair =>
      obtain ⟨n, root⟩ := pair
      simp only [mine] at passed
      by_cases fine : Check.locks root shape = true
      · rw [if_yes fine] at passed
        cases passed
        obtain ⟨found, own⟩ := mine_some mine
        obtain ⟨_, known, alive⟩ := owner_some found
        unfold Check.locks at fine
        simp only [Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true, Bool.not_eq_true',
          List.any_eq_true] at fine
        obtain ⟨same, classes⟩ := fine
        have value := (fits.target found).1
        refine ⟨⟨_, _, fits.locked known alive own (Shape.plain_part same)
          (Shape.plain_width same) ?_⟩, Kept.same frame guest m⟩
        intro choice
        rcases classes with plain | ⟨j, inside, picked⟩
        · rw [plain] at choice
          cases choice
        · exact ⟨j, picked, fits.notes.fulls n root j known alive inside⟩
      · rw [if_no fine] at passed
        cases passed
  | bare a i =>
    unfold Check.step at passed
    cases reach : c.reach a i with
    | none => simp [reach] at passed
    | some pair =>
      obtain ⟨tops, s⟩ := pair
      simp only [reach] at passed
      obtain ⟨b, value_a, part, _, _⟩ := fits.reach reach
      simp only [Machine.step, part]
      cases cells : m.cells b i with
      | cons x rest => trivial
      | nil =>
        cases owner : c.owner a with
        | none =>
          simp only [owner, Option.some.injEq] at passed
          subst passed
          exact ⟨⟨_, _, fits⟩, Kept.same frame guest m⟩
        | some pair =>
          obtain ⟨n, root⟩ := pair
          simp only [owner, Option.some.injEq] at passed
          subst passed
          obtain ⟨_, known, _⟩ := owner_some owner
          have value := (fits.target owner).1
          rw [value_a] at value
          cases value
          exact ⟨⟨_, _, fits.bared known cells⟩, Kept.same frame guest m⟩
  | last r a i others =>
    unfold Check.step at passed
    cases reach : c.reach a i with
    | none => simp [reach] at passed
    | some pair =>
      obtain ⟨tops, s⟩ := pair
      simp only [reach] at passed
      by_cases alone : c.lone a i others = true
      · rw [if_yes alone] at passed
        simp only [Option.some.injEq] at passed
        subst passed
        obtain ⟨b, value_a, part, low, items⟩ := fits.reach reach
        simp only [Machine.step, part]
        cases cells : m.cells b i with
        | nil =>
          by_cases other : (others.any fun j => !(m.cells b j).isEmpty) = true
          · simp only [other, ite_true]
            trivial
          · exfalso
            unfold Check.lone at alone
            cases node : c.node a with
            | none => simp [node] at alone
            | some pair =>
              obtain ⟨names, shape⟩ := pair
              simp only [node, Bool.and_eq_true, List.all_eq_true, List.mem_range,
                Bool.or_eq_true, Bool.not_eq_true', beq_iff_eq, List.contains_iff_mem] at alone
              obtain ⟨class_part, rest⟩ := alone
              obtain ⟨b', value', _, ⟨t0, _, within⟩, _⟩ := fits.node node
              rw [value_a] at value'
              cases value'
              have choice : shape.choice = true :=
                List.any_eq_true.mpr
                  ⟨i, List.mem_range.mpr (Shape.picked_lt class_part), class_part⟩
              obtain ⟨j, picked, full⟩ := fits.within_chosen within choice
              rcases rest j (Shape.picked_lt picked) with (not_class | here) | among
              · rw [picked] at not_class
                cases not_class
              · rw [here, cells] at full
                exact full rfl
              · have none : ∀ x ∈ others, m.cells b x = [] := by simpa using other
                exact full (none j among)
        | cons x rest =>
          have inside_x : x ∈ m.cells b i := by rw [cells]; exact List.mem_cons_self
          refine marked (c.steady a i) ⟨low, x, rfl, (items x inside_x).2⟩ ?_
            ⟨fun n j way => (fits.way_item reach way value_a inside_x).1,
              fun n j came => (by cases came), fun n j y root way value known alive => (by
                cases value
                exact ((fits.way_item reach way value_a inside_x).2 root known alive).2),
              fun n j root came => (by cases came)⟩
          intro on tops' u x' seen value live
          have same : Seen.item tops s = .item tops' u := by
            simpa [Check.set] using seen
          cases same
          have here : x = x' := by simpa [Machine.set] using value
          subst here
          exact fits.steady reach on value_a inside_x live
      · rw [if_no alone] at passed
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
    obtain ⟨t, n, root, known, found, here, lent⟩ :=
      fits.settled settled x alive (fun framed => framed)
    obtain ⟨form, is_guest⟩ := fits.lents n root found lent (fits.top_soft known found here)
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
