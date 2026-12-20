import Law.Common

/-!
# Lei 30/2006 (conversion of contravenções into contra-ordenações): illegal gaming, milk hygiene, residual conversion

## Articles formalized
2 (gaming contra-ordenações a) to j), negligence and attempt, Euromilhões exception), 3 (coima frames by alínea group
and person, halved maximum for negligence, one-third raise and floor for reincidence, definition of reincidence),
6 (50/35/15 split of the gaming coimas, quarterly transfer by the SCML), 27 (milk hygiene coimas, accessory forfeiture,
competences, 10/10/20/60 split), 35 (residual conversion of contravenções and transgressões, 60/40 split, exclusions),
38 (entry into force 30 days after publication).

## Modelling choices and readings
* Money in cents (`Law.Cents`), shares in milli-percent (`Law.Rate`); a frame is `⟨lo, hi⟩`.
* Art. 2: games are classified as `scml` (identical to the games granted in exclusive to the SCML), `foreign` (foreign
  games similar to those) or `other`. Each alínea is a predicate on a conduct; "com violação deste regime" (a)) and
  whether the Euromilhões is concerned (n.º 3) are `Bool` inputs.
* Art. 2 n.º 2 makes negligence and attempt punishable; the attempt frame is not fixed in arts. 2-3 and is left out.
* Art. 3 n.º 5: one third of a limit is not always a whole number of cents, so reincidence limits are kept exactly in
  thirds of a cent (`4 * limit`). The floor "não podendo estas ser inferiores ao valor da coima aplicada pela infracção
  anterior desde que os limites mínimo e máximo desta não sejam superiores aos daquela" compares the base (n.os 1-3)
  frames of the earlier and the new infraction; "desta" = the earlier infraction, "daquela" = the new one.
* Art. 3 n.º 6: the prescription period of the first infraction is a parameter (days).
* Art. 27 does not distinguish natural and legal persons nor dolo and negligence. For negligence we apply
  DL 433/1982 art. 17 n.º 4 (read this session), which halves the maximum when the law does not distinguish.
* Art. 35 n.º 4 refers to DL 433/1982 art. 17 (read this session: singular 3,74 € to 3740,98 €, collective maximum
  44891,81 €, negligence maxima 1870,49 € and 22445,91 €). Art. 17 gives no minimum for legal persons: parameter.
* Art. 38: "30 dias após a sua publicação" counted as publication date + 30 days; publication 2006-07-11 (DR header).
  The result, 2006-08-10, is the `vigor` the DB shows for art. 2 (`art38_matches_db_vigor`).

## Findings
* Art. 2 n.º 1 j): «A participação nos jogos ou sorteios estrangeiros cuja exploração seja punível nos termos da
  alínea c)». Alínea c) punishes only soliciting bets on the numbers of the SCML's own exclusive lotteries; foreign games
  are the subject of alíneas f) to h). Depends on the reading. If c) never covers a foreign game, j)
  has no object and the art. 3 n.º 3 frame for j) does not apply (`art2_j_empty`,
  `art3_j_frame_unreachable`); a reference to f) would give it one (`art2_j_fixed_nonempty`). If a
  foreign game that takes bets on the numbers of the SCML's lotteries is within c) («apostas sobre
  os números das lotarias»), j) is narrow but not empty, and there is no defect. The model has no
  such game, so the theorems show only the first reading.

## Notes (not findings)
* Art. 3: negligence excludes reincidence, since n.º 6 requires dolo in both infractions, so n.os 4 and 5 never combine
  (`art3_negligence_never_reincident`).
* Art. 3 n.º 5: the floor never empties the raised frame when the earlier coima lay in its own (possibly raised) frame
  (`art3_reincid_frame_nonempty`).
* Art. 3: the reincidence maxima (4986,67 € singular, 59853,33 € collective) exceed the DL 433/1982 art. 17 general maxima,
  which apply only "se o contrário não resultar de lei"; the base frames stay within them (`art3_base_within_rgco17`).
* Art. 3: halving keeps every frame nonempty (`art3_negligent_frames_nonempty`).
* Art. 27: all four frames share the 2500 € maximum; gravity is graded only by the minimum (`art27_same_max`).
* Art. 3 has vigor 1900-01-01 in the DB (unknown date artefact) while art. 2 has 2006-08-10.

## Left out
Art. 2 n.º 2 attempt frame; art. 6 n.º 2 timing beyond "per quarter"; art. 35 n.º 5 (competence by reference to
DL 433/1982 art. 34 n.º 2, not read) and n.º 7 (subsidiary law). Arts. 29 and 30 are triaged.
-/

namespace Law.Acts.Lei_30_2006.P007

open Law

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.nonempty (f : Frame) : Bool := decide (f.lo ≤ f.hi)

inductive Who | singular | colectiva deriving DecidableEq, Repr
inductive Culpa | dolo | negligencia deriving DecidableEq, Repr

/-! ## Art. 2 -/

/-- Class of game a conduct concerns. -/
inductive Game
  | scml     -- identical to the games granted in exclusive to the SCML
  | foreign  -- foreign game similar to those
  | other
  deriving DecidableEq, Repr

/-- The facts of a conduct, as distinguished by art. 2 n.º 1. -/
inductive Conduct
  | exploit (g : Game) (violatesRegime : Bool)        -- promote / organise / exploit
  | issueSellPublicise (g : Game)                     -- issue, distribute, sell tickets; publicise draws
  | solicitBetsOnNumbers (g : Game)                   -- bets on the numbers of the lotteries
  | subdivideLotariaNacional
  | promoDraw (prize : Cents) (onScmlResultsOrTickets : Bool)
  | introduceSell (g : Game) (inPortugal : Bool)      -- introduce / sell participation supports
  | solicitBetsFor (g : Game)
  | serviceFor (g : Game)                             -- advertising, receiving bets, publishing results
  | participate (g : Game)
  deriving DecidableEq, Repr

inductive Alinea | a | b | c | d | e | f | g | h | i | j deriving DecidableEq, Repr

def allAlineas : List Alinea := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j]

/-- Source: Lei 30/2006 [corpo] art. 2 n.º 1 a) (vigor 2006-08-10). Games whose exploitation each alínea punishes (used by i) and j)). -/
def exploitationPunishable : Alinea → Game → Bool
  | .a, g => g == .scml
  | .b, g => g == .scml
  | .c, g => g == .scml
  | .f, g => g == .foreign
  | .g, g => g == .foreign
  | .h, g => g == .foreign
  | _, _ => false

/-- Source: Lei 30/2006 [corpo] art. 2 n.º 1 (vigor 2006-08-10). Whether a conduct falls under alínea `al` (before the n.º 3 exception). -/
def underAlinea : Alinea → Conduct → Bool
  | .a, .exploit g v => g == .scml && v
  | .b, .issueSellPublicise g => g == .scml
  | .c, .solicitBetsOnNumbers g => g == .scml
  | .d, .subdivideLotariaNacional => true
  -- e): prize "superior a (euro) 25"
  | .e, .promoDraw p s => decide (2500 < p) && s
  | .f, .introduceSell g inPT => g == .foreign && inPT
  | .g, .solicitBetsFor g => g == .foreign
  | .h, .serviceFor g => g == .foreign
  | .i, .participate g => exploitationPunishable .a g || exploitationPunishable .b g
  | .j, .participate g => g == .foreign && exploitationPunishable .c g
  | _, _ => false

/-- Source: Lei 30/2006 [corpo] art. 2 n.º 2 (vigor 2006-08-10). Negligence and attempt are punishable; n.º 3: nothing applies to the Euromilhões. -/
def contraOrdenacao (euromilhoes : Bool) (al : Alinea) (c : Conduct) (_culpa : Culpa) (_attempt : Bool) : Bool :=
  !euromilhoes && underAlinea al c

/-- Finding, if c) never covers a foreign game: alínea j) catches no conduct of this model, which
has no foreign game on the numbers of the SCML's lotteries. -/
theorem art2_j_empty (c : Conduct) : underAlinea .j c = false := by
  cases c <;> simp [underAlinea]
  case participate g => cases g <;> decide

/-- Alínea j) with a reference to f) in the place of c): it catches participation in a foreign
game. -/
def underJFixed : Conduct → Bool
  | .participate g => g == .foreign && exploitationPunishable .f g
  | _ => false

theorem art2_j_fixed_nonempty : underJFixed (.participate .foreign) = true := by decide

/-! ## Art. 3 -/

/-- Source: Lei 30/2006 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Base frames by alínea and person (n.os 1 to 3). -/
def baseFrame : Alinea → Who → Frame
  | .a, .singular | .b, .singular | .c, .singular | .d, .singular => ⟨50000, 374000⟩
  | .a, .colectiva | .b, .colectiva | .c, .colectiva | .d, .colectiva => ⟨200000, 4489000⟩
  | .e, .singular | .f, .singular | .g, .singular | .h, .singular => ⟨100000, 374000⟩
  | .e, .colectiva | .f, .colectiva | .g, .colectiva | .h, .colectiva => ⟨250000, 4489000⟩
  | .i, _ | .j, _ => ⟨7500, 25000⟩

/-- Source: Lei 30/2006 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Negligence halves the maximum. -/
def frame (al : Alinea) (w : Who) : Culpa → Frame
  | .dolo => baseFrame al w
  | .negligencia => ⟨(baseFrame al w).lo, (baseFrame al w).hi / 2⟩

theorem art3_negligent_frames_nonempty :
    ∀ al ∈ allAlineas, ∀ w ∈ [Who.singular, .colectiva], ∀ c ∈ [Culpa.dolo, .negligencia],
      (frame al w c).nonempty = true := by decide

/-- Source: Lei 30/2006 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Reincidence: both infractions dolose, the second after
conviction for the first, within the first's prescription period. -/
def reincidente (prevCulpa newCulpa : Culpa) (convictedBefore : Bool) (gapDays prescriptionDays : Nat) : Bool :=
  prevCulpa == .dolo && newCulpa == .dolo && convictedBefore && decide (gapDays ≤ prescriptionDays)

theorem art3_negligence_never_reincident (p : Culpa) (cv : Bool) (gap pr : Nat) :
    reincidente p .negligencia cv gap pr = false ∧ reincidente .negligencia p cv gap pr = false := by
  cases p <;> simp [reincidente]

/-- A frame in thirds of a cent. -/
structure Frame3 where
  lo3 : Int
  hi3 : Int
  deriving DecidableEq, Repr

/-- Source: Lei 30/2006 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Reincidence frame (thirds of a cent): limits raised
by one third, and not below the earlier coima when the earlier base frame is not above the new one. -/
def reincidFrame (al : Alinea) (w : Who) (prevAl : Alinea) (prevW : Who) (prevFine : Cents) : Frame3 :=
  let cur := baseFrame al w
  let prev := baseFrame prevAl prevW
  let floorApplies := decide (prev.lo ≤ cur.lo ∧ prev.hi ≤ cur.hi)
  ⟨if floorApplies then max (4 * cur.lo) (3 * prevFine) else 4 * cur.lo, 4 * cur.hi⟩

theorem art3_reincid_frame_nonempty (al prevAl : Alinea) (w prevW : Who) (prevFine : Cents)
    (hprev : 3 * prevFine ≤ 4 * (baseFrame prevAl prevW).hi) :
    (reincidFrame al w prevAl prevW prevFine).lo3 ≤ (reincidFrame al w prevAl prevW prevFine).hi3 := by
  have hb : (baseFrame al w).lo ≤ (baseFrame al w).hi := by
    cases al <;> cases w <;> decide
  unfold reincidFrame
  simp only
  split
  · rename_i h
    simp only [decide_eq_true_eq] at h
    unfold Cents at *
    omega
  · unfold Cents at *
    omega

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). General limits: singular 3,74 € to 3740,98 €;
n.º 2 collective maximum 44891,81 €; n.º 3 negligence maxima 1870,49 € / 22445,91 €. Collective minimum: parameter. -/
def rgco17 (colMin : Cents) : Who → Culpa → Frame
  | .singular, .dolo => ⟨374, 374098⟩
  | .singular, .negligencia => ⟨374, 187049⟩
  | .colectiva, .dolo => ⟨colMin, 4489181⟩
  | .colectiva, .negligencia => ⟨colMin, 2244591⟩

theorem art3_base_within_rgco17 :
    ∀ al ∈ allAlineas, ∀ w ∈ [Who.singular, .colectiva],
      (baseFrame al w).hi ≤ (rgco17 0 w .dolo).hi ∧ (rgco17 0 .singular .dolo).lo ≤ (baseFrame al w).lo := by decide

/-- Consequence of `art2_j_empty`, in the same reading: the art. 3 n.º 3 frame for alínea j) applies
to no conduct of this model. -/
theorem art3_j_frame_unreachable (e : Bool) (c : Conduct) (cu : Culpa) (t : Bool) :
    contraOrdenacao e .j c cu t = false := by
  simp [contraOrdenacao, art2_j_empty]

/-! ## Art. 6 -/

/-- Source: Lei 30/2006 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Shares of the gaming coimas: SCML 50 %, IGFSS 35 %, State 15 %. -/
def art6Shares : Rate × Rate × Rate := (50000, 35000, 15000)

/-- Source: Lei 30/2006 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Each quarter the SCML transfers to IGFSS and the State
their shares of what it received (exact, 10⁻⁵ cent). -/
def art6QuarterlyTransfer (receivedInQuarter : Cents) : Int :=
  scaled receivedInQuarter art6Shares.2.1 + scaled receivedInQuarter art6Shares.2.2

theorem art6_scml_keeps_half (x : Cents) :
    x * 100000 - art6QuarterlyTransfer x = scaled x art6Shares.1 := by
  simp only [art6QuarterlyTransfer, art6Shares, scaled]
  unfold Cents Rate at *
  omega

/-! ## Art. 27 -/

inductive Milk27
  | worksNotDone | collectionInstallations | collectionCentres | treatmentCentres  -- n.º 2 a) to d)
  | sickOrNoHealthCard   -- n.º 3
  | transportHygiene     -- n.º 4
  | badContainer         -- n.º 5
  deriving DecidableEq, Repr

def allMilk27 : List Milk27 :=
  [.worksNotDone, .collectionInstallations, .collectionCentres, .treatmentCentres,
   .sickOrNoHealthCard, .transportHygiene, .badContainer]

/-- Source: Lei 30/2006 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Frames of n.os 2 to 5 (no person/culpa distinction). -/
def art27Base : Milk27 → Frame
  | .worksNotDone | .collectionInstallations | .collectionCentres | .treatmentCentres => ⟨25000, 250000⟩
  | .sickOrNoHealthCard => ⟨15000, 250000⟩
  | .transportHygiene => ⟨5000, 250000⟩
  | .badContainer => ⟨2500, 250000⟩

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). Where the law does not distinguish dolo from
negligence, negligence is punished only up to half the maximum (applied to art. 27). -/
def art27Frame (x : Milk27) : Culpa → Frame
  | .dolo => art27Base x
  | .negligencia => ⟨(art27Base x).lo, (art27Base x).hi / 2⟩

theorem art27_same_max : ∀ x ∈ allMilk27, (art27Base x).hi = 250000 := by decide

theorem art27_frames_nonempty_within_rgco17 :
    ∀ x ∈ allMilk27, ∀ c ∈ [Culpa.dolo, .negligencia],
      (art27Frame x c).nonempty = true ∧ (art27Frame x c).hi ≤ (rgco17 0 .singular c).hi ∧
      (rgco17 0 .singular c).lo ≤ (art27Frame x c).lo := by decide

/-- Source: Lei 30/2006 [corpo] art. 27 n.º 6 (vigor 1900-01-01). Forfeiture of products, objects, containers or mechanisms
may be added to the coima, depending on the gravity and culpa (judgment input). -/
def art27ForfeitureAllowed (coimaApplied gravityAndCulpaJustify : Bool) : Bool :=
  coimaApplied && gravityAndCulpaJustify

inductive Authority | draOfArea | dgVeterinaria deriving DecidableEq, Repr

/-- Source: Lei 30/2006 [corpo] art. 27 n.º 7 (vigor 1900-01-01). Processing: regional agriculture directorate of the
area (n.º 7); application of coimas and accessory sanctions: director-general of Veterinária (n.º 8). -/
def art27Competent (application : Bool) : Authority :=
  if application then .dgVeterinaria else .draOfArea

/-- Source: Lei 30/2006 [corpo] art. 27 n.º 9 (vigor 1900-01-01). Shares: auto 10 %, instruction 10 %, decision 20 %, State 60 %. -/
def art27Shares : Rate × Rate × Rate × Rate := (10000, 10000, 20000, 60000)

theorem art27_shares_total : art27Shares.1 + art27Shares.2.1 + art27Shares.2.2.1 + art27Shares.2.2.2 = 100000 := by
  decide

/-! ## Art. 35 -/

/-- The penalty an old contravenção / transgressão carried. -/
inductive OldPenalty
  | multaOnly (lo hi : Cents)
  | prisonOrMulta (multaLo multaHi : Cents)
  | prisonOnly
  | prisonAndMulta
  deriving DecidableEq, Repr

/-- Source: Lei 30/2006 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Conversion of the remaining contravenções and
transgressões: n.os 2-3 same amount as the multa; n.º 4 limits of DL 433/1982 art. 17; n.º 8 excludes public passenger
transport and concession tolls; `none` = not converted by this article. -/
def art35Convert (coveredByEarlierArticles transportOrTolls : Bool) (colMin : Cents) (w : Who) (c : Culpa) :
    OldPenalty → Option Frame
  | p =>
    if coveredByEarlierArticles || transportOrTolls then none
    else match p with
      | .multaOnly lo hi => some ⟨lo, hi⟩
      | .prisonOrMulta lo hi => some ⟨lo, hi⟩
      | .prisonOnly | .prisonAndMulta => some (rgco17 colMin w c)

/-- Source: Lei 30/2006 [corpo] art. 35 n.º 6 (vigor 1900-01-01). Proceeds: 60 % State, 40 % the processing service. -/
def art35Shares : Rate × Rate := (60000, 40000)

/-! ## Art. 38 -/

/-- Source: Lei 30/2006 [corpo] art. 38 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def art38EntryIntoForce (publication : Date) : Date := publication.addDays 30

theorem art38_matches_db_vigor : art38EntryIntoForce ⟨2006, 7, 11⟩ = ⟨2006, 8, 10⟩ := by decide

end Law.Acts.Lei_30_2006.P007
