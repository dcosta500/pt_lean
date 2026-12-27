import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 123/2015, Anexo (Estatuto da Ordem dos Engenheiros): vacancies, elections, referendum, discipline (batch 014)

## Articles formalized
* 67 (vacancy): causes, filling by the suplente / next most voted / co-optation, the bastonário's replacement by
  election (first half of the mandate, within three months) or by succession (second half, n.º 4 a)–g)), the
  extraordinary election on loss of quorum (n.º 5) and its 180-day condition (n.º 8), end of mandate (n.º 7).
* 68 (suplentes' mandates): mandates of at most 18 months do not count for the two-mandate limit of art. 63.
* 69 (ordinary and extraordinary elections): classification and the 40 % / 20 % gender rule for lists.
* 72 (electoral rules): the bastonário-and-two-vice-presidents slate (not all of the same region, specialty or sex),
  the D'Hondt allocation of the 72 seats of the assembleia de representantes, the cap on suplente candidates.
* 73, 74 (candidacies 60/45 days, marking 90/60 days before the election).
* 77 (comissão eleitoral nacional): majority of its members; period of functions.
* 82 (appeals): 5 days from the close of the vote, then 8 days from knowledge of the mesa's decision.
* 87 (referendum): simple majority, dissolution (more than half of the members), binding effect.
* 88 (no change to the electoral regulation during the process nor in the 90 preceding days).
* 91 (criminal proceedings): suspension of the disciplinary process for at most one year, then decided there.
* 94 (limitation of disciplinary proceedings): 5 years or the longer criminal period, start by kind of
  infraction, one year from knowledge, interruption, suspension (b) capped at two years).
* 97 n.º 3: proceedings against the bastonário, vice-presidents, CS or CJ members only by absolute majority of the AR.
* 100 (sanctions): the three sanctions, suspension up to 15 years, the conditions, unpaid quotas (> 12 months,
  culpable), removal from office, recidivism (5 years after the conviction became final).
* 101 (grading): attenuating a) (> 5 years without sanction) and aggravating f) (> half the alçada da Relação).
* 102 (accessory sanctions): the list, cumulation, inelegibility up to 15 years, forfeiture to the Order.
* 104 (suspended sanctions): 1 to 5 years, ends on a new final conviction.
* 105 (suspension above two years): public hearing and two thirds of the members of the organ.
* 109 (limitation of sanctions): 2, 4, 5 years from the day after the decision becomes final.
* 110 (record): b) and c) recorded, b) removed five years after it was served.
* 112 (forms of process): inquiry vs disciplinary process, provisional suspension (n.º 6), the €100–5 000 /
  €1 000–50 000 deposit within 10 working days, continuation or archiving (n.ºs 8–9).
* 114 (preventive suspension): hearing, two thirds of the members in office, only for suspension-level
  infractions, at most three months, deducted.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* «por um período superior a cinco anos, seguidos ou interpolados» (art. 101 n.º 2 a)) and «que não
  ultrapassem 18 meses» (art. 68 n.º 1) are read with days: five years and one day is more than five
  years, 18 months and one day exceeds 18 months. The input has the whole months and the days beyond
  them; for art. 101 the caller adds up the periods.
* Periods of years are in months, short periods in days; the day numbers are inputs (how working days are
  counted is outside these articles). Judgment facts (culpa, gravity, "não possa ser convenientemente resolvida",
  "manifestamente inaplicável") are `Bool` inputs.
* 67 n.ºs 3–4: the mandate is 36 months (art. 62 n.º 1, defined locally); "primeira metade" is month < 18 and "a
  partir da segunda metade" month ≥ 18, so the two cases partition the mandate (`bastonario_cases_partition`).
* 69 n.º 4 and 87 n.º 3 reuse `Law.Profissoes.Ordens.genderOk` and `binding` (same wording as Lei 2/2013).
  "mais de 66 % dos votos" is read over the votes cast.
* 72 n.º 4: the D'Hondt method is applied to the member counts per specialty (or per region) for the 72 seats;
  ties go to the earlier list. The joint specialty × territory constraint is not modelled.
* 94: the counted time runs from the later of the start (n.º 4) and the last interruption (n.º 7), minus the
  suspensions; the n.º 8 a) suspension is bounded by the one year of art. 91 n.º 3 (`limitation_suspension_bound`).
* 97 n.º 3 and 77 n.º 3: "maioria absoluta" / "maioria dos seus membros" are over the members of the organ (input).

## Notes (not findings)
* A three-person slate (bastonário + 2 vice-presidents, art. 72 n.º 1) can never meet the 40 % rule of 69 n.º 4
  (`slate_of_three_never_forty_percent`); art. 72 n.º 1 itself only asks for "not all of the same sex", which is
  what the exception "manifestamente inaplicável" leaves. Not a finding.
* 105 n.º 2 counts two thirds of the members of the organ, 114 n.º 1 two thirds of the members in office
  (`preventive_vs_long_suspension_base`): different bases, both explicit.
* A 15-year suspension (100 n.º 1 c)) prescribes in 5 years (109 n.º 1 c)) if not executed; this concerns only
  the start of execution.
* 100 n.º 10 read literally ("antes de decorrido o prazo de cinco anos após ... definitiva a condenação") also
  catches an act committed before the first conviction, which is accumulation (101 n.º 3 d));
  `recidivism_literal_overlaps_accumulation`. The natural reading requires a prior final conviction.
* 110: a suspension stays on the record indefinitely (n.º 4 removes only b)).

## Findings
* 67 n.º 3 vs 74 and 69 n.ºs 2–3: depends on the reading. The bastonário vacancy in the first half
  of the mandate is filled «por eleição do órgão bastonário e vice-presidentes, nos três meses
  seguintes». Art. 69 n.º 1 knows only ordinary and extraordinary elections, and this one fits
  neither definition: it is not for a complete mandate (n.º 2), nor for the loss of quorum of 67
  n.º 5 (n.º 3). The notice of art. 74 depends on the kind:
  - not extraordinary, so the general 90 days: the three months can be too short (vacancy on 1 Feb
    2027, deadline 1 May 2027 = 89 days) (`bastonario_election_infeasible_ordinary_notice`);
  - extraordinary, so 60 days, and it fits (`bastonario_election_feasible_extraordinary_notice`).
  Art. 69 n.º 1 (no third kind), art. 62 n.º 2 (an extraordinary election can be for any organ) and
  the special deadline of 67 n.º 3 point to the second reading.

## Left out
67 n.º 4 b)–g) and n.º 6 (which organ appoints; encoded only as an enumeration), 69 n.º 5 and 72 n.ºs 2, 5, 7–10
(list form and individual candidacies), 77 n.ºs 1–2, 4–5 (composition, coordination powers), 91 n.ºs 1–2, 4, 6–8
(independence and communications), 97 n.ºs 1–2, 110 n.ºs 2–3 and 112 n.ºs 1–5 beyond the choice of form.
-/

namespace Law.Acts.Lei_123_2015.P014

open Law

/-! ## Vacancies and mandates (arts. 62, 63, 67, 68) -/

/-- Source: Lei 123/2015 [anexo] art. 62 n.º 1 (vigor 2024-04-01). Mandates last three years (36 months). -/
def mandateMonths : Nat := 36

/-- Source: Lei 123/2015 [anexo] art. 63 (vigor 1900-01-01). The same office may not be held for more than two
consecutive mandates; `consecutiveCounted` is the number of counted consecutive mandates already held. -/
def mayStandAgain (consecutiveCounted : Nat) : Bool := consecutiveCounted < 2

/-- Causes of vacancy listed in art. 67 n.ºs 1, 3 and 4. -/
inductive VacancyCause
  | renuncia | morte | impedimentoProlongado | sancaoMaisGraveQueAdvertencia | alheamento | perdaQualidadeEfetivo
  deriving DecidableEq, Repr

/-- Organs, for the filling rule of art. 67 n.º 1. -/
inductive Organ
  | bastonarioVP | assembleiaRepresentantes | conselhoAdmissaoQualificacao | other
  deriving DecidableEq, Repr

/-- How a vacant seat is filled. -/
inductive Filling
  | suplenteSameList | nextMostVoted | cooptation | electionWithin3Months | succession
  deriving DecidableEq, Repr

/-- Source: Lei 123/2015 [anexo] art. 67 n.ºs 1–2 (vigor 2024-04-01). Ordinary seats: the suplente of the same list
of the last election; in the AR and the CAQ the next most voted member; where no substitute exists, co-optation by
the organ (n.º 2). -/
def fillSeat (o : Organ) (substituteAvailable : Bool) : Filling :=
  if !substituteAvailable then .cooptation
  else match o with
    | .assembleiaRepresentantes | .conselhoAdmissaoQualificacao => .nextMostVoted
    | _ => .suplenteSameList

/-- Source: Lei 123/2015 [anexo] art. 67 n.ºs 3–4 (vigor 2024-04-01). The bastonário's vacancy at month `m` of the
36-month mandate: in the first half, election of the organ within three months; from the second half, succession
(n.º 4 a)). -/
def fillBastonario (m : Nat) : Filling :=
  if 2 * m < mandateMonths then .electionWithin3Months else .succession

theorem bastonario_cases_partition (m : Nat) :
    (fillBastonario m = .electionWithin3Months ↔ m < 18) ∧ (fillBastonario m = .succession ↔ 18 ≤ m) := by
  unfold fillBastonario mandateMonths
  constructor <;> constructor <;> intro h <;> (try split at h) <;> (try simp_all) <;> (try split) <;>
    (try simp_all) <;> omega

/-- A vice-president as seen by art. 67 n.º 4 a): months in office and professional cédula number. -/
structure VP where
  monthsInOffice : Nat
  cedula : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 123/2015 [anexo] art. 67 n.º 4 a) (vigor 2024-04-01). The bastonário is succeeded by the
vice-president longest in office or, if that does not decide, by the one with the lowest cédula number. -/
def successor (a b : VP) : VP :=
  if a.monthsInOffice > b.monthsInOffice then a
  else if b.monthsInOffice > a.monthsInOffice then b
  else if a.cedula ≤ b.cedula then a else b

theorem successor_symmetric (a b : VP) (h : a.cedula ≠ b.cedula) : successor a b = successor b a := by
  unfold successor
  repeat' split
  all_goals first | rfl | omega | (cases a; cases b; simp_all; omega)

/-- Who fills each office from the second half (art. 67 n.º 4 b)–g)). -/
inductive Office4
  | vpNacional | presidenteCDRegiao | vpSecTesCDRegiao | presidenteCS | presidenteCJ | vpCJ
  deriving DecidableEq, Repr

/-- Source: Lei 123/2015 [anexo] art. 67 n.º 4 b)–g) (vigor 2024-04-01). Offices filled by co-optation or
agreement (b), e), g)) versus by an office-holder designated by the statute (c), d), f)). -/
def byAgreement : Office4 → Bool
  | .vpNacional | .presidenteCS | .vpCJ => true
  | _ => false

/-- Source: Lei 123/2015 [anexo] art. 67 n.ºs 5 and 8 (vigor 2024-04-01). On loss of quorum after the vacancy of
most seats (not for the bastonário-and-vice-presidents organ) the organ is elected within three months, but only if
more than 180 days remain until the ordinary elections. -/
def extraordinaryElectionDue (o : Organ) (vacantSeats seats daysToOrdinary : Nat) : Bool :=
  o != .bastonarioVP && 2 * vacantSeats > seats && daysToOrdinary > 180

theorem no_extraordinary_for_bastonario_organ (v s d : Nat) :
    extraordinaryElectionDue .bastonarioVP v s d = false := by
  simp [extraordinaryElectionDue]

/-- Source: Lei 123/2015 [anexo] art. 67 n.º 7 (vigor 2024-04-01). Substitutes end the replaced member's mandate:
the months they serve, entering at month `m`. -/
def substituteServes (m : Nat) : Nat := mandateMonths - m

/-- More than `limit` months: `days` are the days beyond the whole `months`. -/
def moreThanMonths (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: Lei 123/2015 [anexo] art. 68 n.º 1 (vigor 2024-04-01). Mandates of suplentes, of members
elected in extraordinary elections, appointed or co-opted, not exceeding 18 months, do not count for
art. 63.

`days`: days served beyond the whole months. -/
def countsForRenewal (substitute : Bool) (served days : Nat) : Bool :=
  !substitute || moreThanMonths 18 served days

/-- A mandate of 18 months and ten days exceeds 18 months; one of 18 months to the day does not. -/
example : countsForRenewal true 18 10 = true ∧ countsForRenewal true 18 0 = false := by decide

/-- With the 36-month mandate, a substitute entering at the start of month `m` (no days beyond the
whole months) counts for art. 63 only if `m` is before the half (month 18). -/
theorem substitute_counts_iff_first_half (m : Nat) (hm : m ≤ 36) :
    countsForRenewal true (substituteServes m) 0 = true ↔ m < 18 := by
  unfold countsForRenewal moreThanMonths substituteServes mandateMonths
  simp
  omega

/-! ## Elections (arts. 69, 72, 73, 74, 77, 82, 88) -/

inductive ElectionKind | ordinaria | extraordinaria
  deriving DecidableEq, Repr

/-- Source: Lei 123/2015 [anexo] art. 69 n.ºs 1–3 (vigor 2024-04-01). Ordinary elections elect full mandates;
extraordinary elections are those held on loss of quorum under art. 67 n.º 5. `none`: neither definition applies. -/
def classify (fullMandate quorumLoss : Bool) : Option ElectionKind :=
  if fullMandate then some .ordinaria else if quorumLoss then some .extraordinaria else none

/-- Source: Lei 123/2015 [anexo] art. 69 n.º 4 (vigor 2024-04-01). A list of `n` candidates with `w` of one sex is
admissible if each sex is at least 40 %, unless the less represented sex is below 20 % of the electorate or the rule
is manifestly inapplicable. `lessRepPermille` is that sex's share of the electorate in ‰. -/
def listGenderOk (n w lessRepPermille : Nat) (manifestlyInapplicable : Bool) : Prop :=
  Law.Profissoes.Ordens.genderOk n w ∨ lessRepPermille < 200 ∨ manifestlyInapplicable = true

/-- Source: Lei 123/2015 [anexo] art. 72 n.º 1 (vigor 2024-04-01). The bastonário and the two vice-presidents are
elected on one closed list; they may not all be of the same region, of the same specialty or of the same sex. -/
structure Candidate where
  region : Nat
  specialty : Nat
  female : Bool
  deriving DecidableEq, Repr

def notAllSame {α : Type} [DecidableEq α] (a b c : α) : Bool := !(a = b ∧ b = c)

def slateOk (b v1 v2 : Candidate) : Bool :=
  notAllSame b.region v1.region v2.region && notAllSame b.specialty v1.specialty v2.specialty &&
    notAllSame b.female v1.female v2.female

/-- The three-person slate can never satisfy the 40 % rule; only the exceptions of 69 n.º 4 save it. -/
theorem slate_of_three_never_forty_percent (w : Nat) : ¬ Law.Profissoes.Ordens.genderOk 3 w := by
  unfold Law.Profissoes.Ordens.genderOk; omega

/-- Source: Lei 123/2015 [anexo] art. 72 n.º 4 (vigor 2024-04-01). The assembleia de representantes has 72 members. -/
def arSeats : Nat := 72

/-- Index of the largest D'Hondt quotient `v / (s+1)` (compared by cross-multiplication; first wins ties). -/
def dhondtBest : List (Nat × Nat) → Nat → Option Nat → Nat × Nat → Option Nat
  | [], _, best, _ => best
  | (v, s) :: rest, i, best, (bv, bs) =>
    if best.isNone || v * (bs + 1) > bv * (s + 1) then dhondtBest rest (i + 1) (some i) (v, s)
    else dhondtBest rest (i + 1) best (bv, bs)

def incAt : List Nat → Nat → List Nat
  | [], _ => []
  | x :: xs, 0 => (x + 1) :: xs
  | x :: xs, k + 1 => x :: incAt xs k

/-- Source: Lei 123/2015 [anexo] art. 72 n.º 4 (vigor 2024-04-01). D'Hondt allocation of `seats` seats to groups
(specialties or regions) proportional to `members`. -/
def dhondt (members : List Nat) : Nat → List Nat
  | 0 => members.map (fun _ => 0)
  | k + 1 =>
    let s := dhondt members k
    match dhondtBest (members.zip s) 0 none (0, 0) with
    | some i => incAt s i
    | none => s

example : dhondt [500, 300, 200] arSeats = [36, 22, 14] := by decide +kernel

/-- Source: Lei 123/2015 [anexo] art. 72 n.º 11 (vigor 2024-04-01). Suplente candidates: none for the
bastonário-and-vice-presidents organ; at most one tenth in the AR; at most one third elsewhere. -/
def suplentesOk (o : Organ) (eligible suplentes : Nat) : Bool :=
  match o with
  | .bastonarioVP => suplentes == 0
  | .assembleiaRepresentantes => 10 * suplentes ≤ eligible
  | _ => 3 * suplentes ≤ eligible

theorem ar_at_most_seven_suplentes (s : Nat) : suplentesOk .assembleiaRepresentantes arSeats s = true ↔ s ≤ 7 := by
  unfold suplentesOk arSeats; simp; omega

/-- Source: Lei 123/2015 [anexo] art. 73 (vigor 2024-04-01). Candidacies at least 60 days (45 for extraordinary
elections) before the election date. Days are day numbers. -/
def candidacyMinDays : ElectionKind → Nat
  | .ordinaria => 60
  | .extraordinaria => 45

def candidacyOk (k : ElectionKind) (filed election : Nat) : Prop := filed + candidacyMinDays k ≤ election

/-- Source: Lei 123/2015 [anexo] art. 74 (vigor 2024-04-01). The conselho diretivo nacional marks the date at least
90 days (60 for extraordinary elections) before the election. -/
def markingMinDays : ElectionKind → Nat
  | .ordinaria => 90
  | .extraordinaria => 60

def markingOk (k : ElectionKind) (marked election : Nat) : Prop := marked + markingMinDays k ≤ election

/-- Between the marking and the candidacy deadline at least 30 days (ordinary) or 15 days (extraordinary) can run. -/
theorem candidacy_window (k : ElectionKind) :
    markingMinDays k - candidacyMinDays k = (match k with | .ordinaria => 30 | .extraordinaria => 15) := by
  cases k <;> rfl

/-- Three calendar months after `t` (same day number, clamped to the month's length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 123/2015 [anexo] art. 67 n.º 3 (vigor 2024-04-01). The election replacing the bastonário must be
held within three months of the vacancy and marked under art. 74 with notice of kind `k`. -/
def bastonarioElectionOk (k : ElectionKind) (vacancy : Date) (marked election : Nat) : Prop :=
  vacancy.toDays ≤ marked ∧ markingOk k marked election ∧ election ≤ (addMonths vacancy 3).toDays

/-- Finding that depends on the reading of art. 69 n.ºs 2–3. If the general 90-day notice applies, a
vacancy on 1 February 2027 cannot be filled by election within three months (1 May 2027 is 89 days
later). -/
theorem bastonario_election_infeasible_ordinary_notice (marked election : Nat) :
    ¬ bastonarioElectionOk .ordinaria ⟨2027, 2, 1⟩ marked election := by
  intro ⟨h1, h2, h3⟩
  have e1 : (addMonths ⟨2027, 2, 1⟩ 3).toDays = (Date.toDays ⟨2027, 2, 1⟩) + 89 := by decide
  simp only [markingOk, markingMinDays] at h2
  omega

/-- The other reading: with the 60-day notice of extraordinary elections the same vacancy can be
filled. -/
theorem bastonario_election_feasible_extraordinary_notice :
    bastonarioElectionOk .extraordinaria ⟨2027, 2, 1⟩ (Date.toDays ⟨2027, 2, 1⟩) (Date.toDays ⟨2027, 2, 1⟩ + 60) := by
  refine ⟨Nat.le_refl _, ?_, ?_⟩
  · simp only [markingOk, markingMinDays]; omega
  · decide

/-- Source: Lei 123/2015 [anexo] art. 77 n.ºs 3 and 6 (vigor 2024-04-01). The national electoral commission decides
by a majority of its members, and acts from the day the bastonário announces the election date until the
proclamation of the winning lists. -/
def cenDecides (members favor : Nat) : Bool := 2 * favor > members

def cenInFunction (announced proclaimed day : Nat) : Bool := announced ≤ day && day ≤ proclaimed

/-- Source: Lei 123/2015 [anexo] art. 82 n.ºs 1–2 (vigor 2024-04-01). Appeal to the mesa of the regional assembly
within 5 days of the close of the vote; appeal to the conselho de supervisão within 8 days of knowledge of the
mesa's decision. -/
def appealToMesaInTime (closed filed : Nat) : Bool := closed ≤ filed && filed ≤ closed + 5

def appealToCSInTime (known filed : Nat) : Bool := known ≤ filed && filed ≤ known + 8

/-- Source: Lei 123/2015 [anexo] art. 88 (vigor 2024-04-01). The regulation of elections and referendums may not be
amended during the electoral or referendum process (days `start`..`stop`) nor in the 90 preceding days. -/
def regulationAmendmentAllowed (start stop day : Nat) : Bool := day + 90 < start || stop < day

theorem amendment_window (start stop day : Nat) :
    regulationAmendmentAllowed start stop day = false ↔ start ≤ day + 90 ∧ day ≤ stop := by
  unfold regulationAmendmentAllowed; simp <;> omega

/-! ## Referendum (art. 87) -/

/-- Source: Lei 123/2015 [anexo] art. 87 n.ºs 1–2 (vigor 2024-04-01). Result: simple majority of the valid votes;
for dissolution, the express vote of more than half of the effective members on the rolls (`m`). -/
def referendumApproved (dissolution : Bool) (m yes no : Nat) : Prop :=
  if dissolution then 2 * yes > m else yes > no

/-- Source: Lei 123/2015 [anexo] art. 87 n.º 3 (vigor 2024-04-01). Binding if more than half of the members vote,
or the proposal obtains more than 66 % of the votes with participation above 40 % (same rule as Lei 2/2013). -/
def referendumBinding (m voters yes : Nat) : Prop := Law.Profissoes.Ordens.binding m voters yes

/-- An approved dissolution referendum is always binding (its yes votes already exceed half of the members). -/
theorem dissolution_approved_is_binding (m voters yes no : Nat) (hv : yes ≤ voters)
    (h : referendumApproved true m yes no) : referendumBinding m voters yes := by
  unfold referendumApproved at h; unfold referendumBinding Law.Profissoes.Ordens.binding; simp at h; omega

/-! ## Disciplinary process and limitation (arts. 91, 94, 97) -/

/-- Source: Lei 123/2015 [anexo] art. 91 n.ºs 3 and 5 (vigor 2024-04-01). Where a criminal case on the same facts
raises a question that cannot be conveniently resolved in the disciplinary process, the latter may be suspended for
at most one year (12 months); after that period the question is decided in the disciplinary process. -/
def suspensionForCriminalOk (criminalCase cannotResolve : Bool) (months : Nat) : Bool :=
  criminalCase && cannotResolve && months ≤ 12

def questionDecidedInDisciplinary (suspendedSince now : Nat) (resolvedInCriminal : Bool) : Bool :=
  !resolvedInCriminal && suspendedSince + 12 ≤ now

inductive InfractionKind | instantanea | continuada | permanente
  deriving DecidableEq, Repr

/-- Source: Lei 123/2015 [anexo] art. 94 n.ºs 3–4 (vigor 1900-01-01). Start of the limitation period: the act, the
last act, or the day the consummation ceases. -/
def limitationStart : InfractionKind → (act lastAct cessation : Nat) → Nat
  | .instantanea, a, _, _ => a
  | .continuada, _, l, _ => l
  | .permanente, _, _, c => c

/-- Source: Lei 123/2015 [anexo] art. 94 n.ºs 1–2 (vigor 1900-01-01). Five years (60 months), or the longer criminal
limitation period when the infraction is also a crime. -/
def limitationPeriod (crimePeriod : Option Nat) : Nat :=
  match crimePeriod with
  | some c => max 60 c
  | none => 60

/-- Source: Lei 123/2015 [anexo] art. 94 n.ºs 6–10 (vigor 1900-01-01). Counted months: from the later of the start
and the last interruption (notification of the instauration or of the accusation), minus the suspensions of n.º 8
a) (waiting for the criminal accusation) and b) (decision not notifiable through the arguido's fault, at most two
years). -/
def countedMonths (start lastInterruption now suspA suspB : Nat) : Nat :=
  now - max start lastInterruption - (suspA + min suspB 24)

/-- Source: Lei 123/2015 [anexo] art. 94 n.ºs 1 and 5 (vigor 1900-01-01). The proceedings are time-barred when the
counted time reaches the period, or when the process was not opened within one year of knowledge or participation. -/
def timeBarred (crimePeriod : Option Nat) (start lastInterruption now suspA suspB : Nat)
    (knowledge : Nat) (processOpened : Bool) : Bool :=
  limitationPeriod crimePeriod ≤ countedMonths start lastInterruption now suspA suspB ||
    (!processOpened && knowledge + 12 ≤ now)

/-- With the one-year cap of art. 91 n.º 3 on the n.º 8 a) suspension, suspensions add at most 36 months. -/
theorem limitation_suspension_bound (suspA suspB : Nat) (hA : suspA ≤ 12) : suspA + min suspB 24 ≤ 36 := by
  omega

/-- Source: Lei 123/2015 [anexo] art. 97 n.º 3 (vigor 2024-04-01). Proceedings against the bastonário, the
vice-presidents or members of the conselho de supervisão or jurisdicional in office require a deliberation of the
assembleia de representantes by absolute majority (`arMembers` the base). -/
def mayInstitute (protectedOfficeHolder : Bool) (arMembers arFavor : Nat) : Bool :=
  !protectedOfficeHolder || 2 * arFavor > arMembers

/-! ## Sanctions (arts. 100–110) -/

/-- Source: Lei 123/2015 [anexo] art. 100 n.º 1 (vigor 1900-01-01). Advertência, repreensão registada, suspensão
(in months) up to 15 years. -/
inductive Sanction | advertencia | repreensao | suspensao (months : Nat)
  deriving DecidableEq, Repr

def Sanction.valid : Sanction → Bool
  | .suspensao m => 0 < m && m ≤ 180
  | _ => true

/-- Source: Lei 123/2015 [anexo] art. 100 n.ºs 2–5 (vigor 1900-01-01). Which sanction applies: advertência for light
infractions, repreensão for serious ones, suspension for serious ones endangering life, physical integrity or
gravely harming honour or property, and for culpable non-payment of quotas for more than 12 months. -/
def sanctionAvailable (light serious endangers : Bool) (quotaCulpable : Bool)
    (quotaUnpaidSince today : Date) : Sanction → Bool
  | .advertencia => light
  | .repreensao => serious
  | .suspensao m => (Sanction.suspensao m).valid && ((serious && endangers) ||
      (quotaCulpable && decide (Law.Prazos.addMonths quotaUnpaidSince 12 < today)))

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example : [10, 11].map (fun d => sanctionAvailable false false false true ⟨2025, 1, 10⟩
    ⟨2026, 1, d⟩ (.suspensao 6)) = [false, true] := by
  decide

/-- Source: Lei 123/2015 [anexo] art. 100 n.º 7 (vigor 1900-01-01). Any sanction above advertência removes the
member from office immediately (and makes the seat vacant under art. 67 n.º 1). -/
def removesFromOffice : Sanction → Bool
  | .advertencia => false
  | _ => true

/-- Source: Lei 123/2015 [anexo] art. 100 n.º 10 (vigor 1900-01-01). Recidivism: repeating the conduct before five
years (60 months) from the day the previous conviction became final. `literal` drops the requirement that the new
act follow the conviction. -/
def recidivism (literal : Bool) (finalConviction newAct : Nat) : Bool :=
  newAct < finalConviction + 60 && (literal || finalConviction ≤ newAct)

/-- Source: Lei 123/2015 [anexo] art. 101 n.º 3 d) (vigor 1900-01-01). Accumulation: another infraction committed
before the previous one was punished. -/
def accumulation (firstAct finalConviction newAct : Nat) : Bool := firstAct < newAct && newAct < finalConviction

theorem recidivism_literal_overlaps_accumulation :
    recidivism true 24 12 = true ∧ accumulation 0 24 12 = true ∧ recidivism false 24 12 = false := by decide

/-- Source: Lei 123/2015 [anexo] art. 101 n.º 2 a) (vigor 1900-01-01). Attenuating: more than five
years of effective practice without sanction.

`daysWithoutSanction`: days beyond the whole months. -/
def attenuatingPractice (monthsWithoutSanction daysWithoutSanction : Nat) : Bool :=
  moreThanMonths 60 monthsWithoutSanction daysWithoutSanction

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : attenuatingPractice 60 20 = true ∧ attenuatingPractice 60 0 = false := by decide

/-- Source: Lei 123/2015 [anexo] art. 101 n.º 3 f) (vigor 1900-01-01). Aggravating: damage exceeding
half of the alçada of the Relação (cents). -/
def aggravatingDamage (alcadaRelacao damage : Nat) : Bool := 2 * damage > alcadaRelacao

/-- The damage threshold coincides with the OSAE one already formalized. -/
theorem damage_threshold_as_osae (ar x : Nat) :
    aggravatingDamage ar x = true ↔ Law.Profissoes.Ordens.osaeDamageAggr ar x := by
  unfold aggravatingDamage Law.Profissoes.Ordens.osaeDamageAggr; simp

/-- Source: Lei 123/2015 [anexo] art. 102 n.ºs 1–2 and 4 (vigor 1900-01-01). Accessory sanctions (cumulable); the
inelegibility lasts at most 15 years; the proceeds of c) and d) go to the Order. -/
inductive Accessory | formacao | restituicao | perdaHonorarios | perdaBeneficio | inelegibilidade (months : Nat)
  deriving DecidableEq, Repr

def Accessory.valid : Accessory → Bool
  | .inelegibilidade m => m ≤ 180
  | _ => true

def Accessory.forfeitToOrder : Accessory → Bool
  | .perdaHonorarios | .perdaBeneficio => true
  | _ => false

/-- Source: Lei 123/2015 [anexo] art. 104 (vigor 1900-01-01). A sanction may be suspended for one to five years;
the suspension ends on a final conviction in a new disciplinary process. -/
def sanctionSuspensionOk (months : Nat) : Bool := 12 ≤ months && months ≤ 60

def sanctionSuspensionActive (start months now : Nat) (newFinalConviction : Bool) : Bool :=
  start ≤ now && now < start + months && !newFinalConviction

/-- Source: Lei 123/2015 [anexo] art. 105 (vigor 1900-01-01). A suspension above two years requires a public hearing
and two thirds of the members of the competent organ. -/
def longSuspensionOk (months : Nat) (publicHearing : Bool) (organMembers favor : Nat) : Bool :=
  months ≤ 24 || (publicHearing && 3 * favor ≥ 2 * organMembers)

/-- Source: Lei 123/2015 [anexo] art. 109 (vigor 1900-01-01). Limitation of sanctions: 2, 4 and 5 years, from the
day after the decision becomes final. -/
def sanctionLimitationMonths : Sanction → Nat
  | .advertencia => 24
  | .repreensao => 48
  | .suspensao _ => 60

def sanctionTimeBarred (s : Sanction) (finalDay nowDayAfter : Nat) : Bool :=
  finalDay + 1 + sanctionLimitationMonths s ≤ nowDayAfter

/-- A long suspension can last longer than its own limitation period. -/
theorem suspension_longer_than_limitation :
    (Sanction.suspensao 180).valid = true ∧ sanctionLimitationMonths (.suspensao 180) < 180 := by decide

/-- Source: Lei 123/2015 [anexo] art. 110 n.ºs 1 and 4 (vigor 1900-01-01). The record holds b) and c); a b) is
removed five years after it was served. Returns whether the sanction is on the record at `now` (months). -/
def onRecord (s : Sanction) (served now : Nat) : Bool :=
  match s with
  | .advertencia => false
  | .repreensao => now < served + 60
  | .suspensao _ => true

/-! ## Forms of process, provisional and preventive suspension (arts. 112, 114) -/

/-- Source: Lei 123/2015 [anexo] art. 112 n.ºs 2–3 (vigor 1900-01-01). Inquiry when the infraction or the offender
cannot be clearly identified; disciplinary process when there is evidence of concrete facts by a member. -/
inductive Form | inquerito | disciplinar
  deriving DecidableEq, Repr

def formOfProcess (identifiedAndConcrete : Bool) : Form := if identifiedAndConcrete then .disciplinar else .inquerito

/-- Source: Lei 123/2015 [anexo] art. 112 n.º 6 (vigor 1900-01-01). Provisional suspension: only for infractions
punishable with advertência or repreensão, no previous provisional suspension for the same kind, no high culpa. -/
def provisionalSuspensionAllowed (s : Sanction) (previousSameKind highCulpa : Bool) : Bool :=
  (match s with | .suspensao _ => false | _ => true) && !previousSameKind && !highCulpa

/-- Source: Lei 123/2015 [anexo] art. 112 n.º 7 a) (vigor 1900-01-01). The deposit, paid within 10 working days:
€100 to €5 000 for natural persons, €1 000 to €50 000 for legal persons (cents). -/
def depositOk (legalPerson : Bool) (amount : Cents) (workingDaysToPay : Nat) : Bool :=
  workingDaysToPay ≤ 10 &&
    (if legalPerson then decide (100000 ≤ amount ∧ amount ≤ 5000000)
     else decide (10000 ≤ amount ∧ amount ≤ 500000))

/-- The two deposit frames overlap between €1 000 and €5 000. -/
theorem deposit_frames_overlap (a : Cents) :
    (depositOk true a 10 = true ∧ depositOk false a 10 = true) ↔ 100000 ≤ a ∧ a ≤ 500000 := by
  unfold depositOk Cents at *; simp; omega

/-- Source: Lei 123/2015 [anexo] art. 112 n.ºs 8–9 (vigor 1900-01-01). Complying with the measures: archiving and
refund of the sums; otherwise the suspended process continues. -/
inductive AfterProvisional | archivedWithRefund | continues
  deriving DecidableEq, Repr

def afterProvisional (complied : Bool) : AfterProvisional :=
  if complied then .archivedWithRefund else .continues

/-- Source: Lei 123/2015 [anexo] art. 114 n.ºs 1–2 (vigor 1900-01-01). Preventive suspension: after hearing the
arguido (or his failure to appear when notified), by two thirds of the members in office of the competent organ,
only where the infraction carries the suspension sanction. -/
def preventiveAllowed (heardOrAbsent carriesSuspension : Bool) (inOffice favor : Nat) : Bool :=
  heardOrAbsent && carriesSuspension && 3 * favor ≥ 2 * inOffice

/-- Source: Lei 123/2015 [anexo] art. 114 n.º 3 (vigor 1900-01-01). At most three months, always deducted from the
suspension sanction (both in days). -/
def preventiveDurationOk (days : Nat) : Bool := days ≤ 90

def remainingSuspension (sanctionDays preventiveDays : Nat) : Nat := sanctionDays - preventiveDays

/-- Art. 114 counts members in office, art. 105 all members: with vacancies the former can pass while the latter
fails (here 9 members, 6 in office, 4 votes). -/
theorem preventive_vs_long_suspension_base :
    preventiveAllowed true true 6 4 = true ∧ longSuspensionOk 36 true 9 4 = false := by decide

end Law.Acts.Lei_123_2015.P014
