import Law.Common

/-!
# Varios batch 2066 — entry into force, river-basin plans, regional bodies (Madeira, Azores)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DR 21/1998 [decreto] art. 2`: entry into force "no prazo de 180 dias após a data da sua
  publicação" (publication 1998-09-04, from the DB header) — `dr21_1998_entry`.
* `DR 17/2001`, `DR 18/2001`, `DR 19/2001`, `DR 6/2002 [decreto] art. 2`: the river-basin plans
  (Minho, Tejo, Douro, Sado) last at most eight years and must be revised within six years —
  `basinPlanInForce`, `basinRevisionTimely` (one shared rule, one source line per decree).
* `DRR 4/2001/M [anexo]` art. 5 n.º 1, 4 (three-member direcção, majority of votes), art. 8
  (monthly meetings, quorum of two, simple majority of those present with casting vote, joint
  liability unless dissent recorded in the minutes), art. 11 (extraordinary convocation, 15 days'
  notice, simple majority with casting vote).
* `DRR 2/2011/A [anexo]` art. 10 n.º 1 (president: three-year term, degree ≥ licenciatura),
  art. 11 n.º 1 (executive members: three-year term, no degree requirement), art. 20 n.º 2–4
  (casting vote, monthly meetings with 5 days' notice, self-convocation by at least half),
  art. 31 n.º 4 (clinical/nursing directors: physicians/nurses, three-year term; five years of
  practice only "preferencialmente").
* `DRR 7/2013/A [decreto]` art. 98 n.º 2, 5 (FRE board of three; part-time members' allowance of
  80 % of index 100 when not holding a management post), art. 99 n.º 2 (weekly meetings, simple
  majority), art. 136 n.º 2 (which inspection service covers which island).
* `DRR 9/2015/A [anexo]` art. 6.º-B n.º 1, 2, 3, 7 (ethics committee: odd size 5–11, ≥ 2 external
  members, four-year mandate renewable once, clinical studies require a favourable opinion),
  art. 7 (board of three, three-year term).
* `DRR 11/2020/A [anexo]` art. 7 n.º 1 (three-year mandate; renewal requires written notice at least
  60 days before the end), art. 10 (weekly meetings, majority of the members, casting vote).

## Modelling choices
* Year-based terms: `addYears` keeps month and day (a 29 February start would need CC art. 279 c);
  not relevant to any fixed date here).
* DR 21/1998: "no prazo de 180 dias após a publicação" is read as entry into force on the day that
  is 180 days after publication (`addDays pub 180`) = 1999-03-03. The alternative reading (the day
  after the period ends) gives 1999-03-04; `dr21_1998_readings_differ` shows the one-day gap. Note.
* The start date of the basin plans is not given in the article; it is a parameter.
* "Maioria simples dos presentes" / "maioria de votos": more votes in favour than against among
  those voting; on a tie the president's casting vote decides when the article grants one.
  "Maioria dos membros" (DRR 11/2020/A art. 10): more than half of all members vote in favour; a
  tie between favour and against is resolved by the casting vote (n.º 2).
* Periodic meetings: `periodicCompliant count n` = at least one meeting in each of the first `n`
  periods (months or weeks).
* "Periodicidade bienal" (DRR 4/2001/M art. 11 n.º 2) is not encoded: it can mean every two years
  or twice a year; the article does not say. Note.
* Money in cents, rates in milli-percent; the value of index 100 is a parameter.
* Judgment inputs (a degree being "adequada", "reconhecido mérito", the preference for five years of
  practice or for experience) are named inputs or left out where they are only preferences.

## Theorems
* `basin_revision_before_expiry`: the six-year revision deadline always falls before the eight-year
  maximum duration.
* `dra4_8_two_present_tie_president`: with the quorum of two, a 1–1 split passes iff the president
  voted in favour.
* `dra4_8_dissent_frees`: recording dissent is the only exemption from joint liability.
* `dra4_11_notice_inclusive`.
* `drr2_vogal_without_degree`: a non-graduate may be an executive member but not the president.
* `drr2_31_years_irrelevant`: years of practice never decide eligibility (art. 31 n.º 4).
* `drr2_20_half_initiative_even`: with an even number of members exactly half suffice.
* `ces_sizes`: the admissible ethics-committee sizes are exactly 5, 7, 9, 11;
  `ces_max_service`: at most eight years in total.
* `ces_study_needs_opinion`.
* `irt_cover_partition`: every one of the nine islands is covered by exactly one service.
* `fre_allowance_zero_for_managers`.
* `drr11_renewal_deadline_inclusive`: a notice given exactly 60 days before the end is in time.
* `drr11_10_absent_blocks`: under "maioria dos membros" an absence can defeat a measure that has
  more votes for than against among those present (e.g. 5 members, 2–1 with two absent).

## Notes (not findings)
* DRR 11/2020/A art. 10 n.º 2 grants a casting vote "em caso de empate" while requiring a majority
  of the members; the casting vote therefore also cures ties where fewer than half voted in
  favour (e.g. 1–1 of five). This is how the text reads; not claimed as an error.
* DRR 4/2001/M art. 5 n.º 4 has no casting vote, but with three members all voting no tie is
  possible (`dra4_5_no_tie_full`).

## Triaged
DRR 7/2013/A art. 81 and DRR 8/2021/A arts. 10, 16, 21, 41 (organisational).

## Findings
None.
-/

namespace Law.Acts.Varios.P2066

open Law

/-- Same month and day, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- At least one meeting in each of the first `n` periods (months or weeks). -/
def periodicCompliant (count : Nat → Nat) (n : Nat) : Prop := ∀ i, i < n → 1 ≤ count i

/-! ## DR 21/1998 art. 2 -/

/-- Publication date of DR 21/98 (DR n.º 204/1998, Série I-B, 1998-09-04, from the DB header). -/
def dr21_1998_pub : Date := ⟨1998, 9, 4⟩

/-- Source: DR 21/1998 [decreto] art. 2 (vigor 1900-01-01). "Entra em vigor no prazo de 180 dias
após a data da sua publicação": the entry-into-force date, 180 days after publication. -/
def dr21_1998_entry : Date := dr21_1998_pub.addDays 180

theorem dr21_1998_entry_value : dr21_1998_entry = ⟨1999, 3, 3⟩ := by decide +kernel

/-- The alternative reading (day after the 180-day period) differs by exactly one day. -/
theorem dr21_1998_readings_differ :
    dr21_1998_pub.addDays 181 = ⟨1999, 3, 4⟩ ∧ dr21_1998_pub.addDays 181 ≠ dr21_1998_entry := by
  decide +kernel

/-! ## River-basin plans (DR 17/2001, 18/2001, 19/2001, 6/2002, art. 2) -/

/-- Maximum duration of a river-basin plan, in years. -/
def basinMaxYears : Nat := 8
/-- Maximum period before revision, in years. -/
def basinRevisionYears : Nat := 6

/-- Source: DR 17/2001 [decreto] art. 2 (vigor 1900-01-01). Plano de Bacia Hidrográfica do Minho:
"duração máxima de oito anos" — the plan (started `start`) is still within its duration on `t`.
Source: DR 18/2001 [decreto] art. 2 (vigor 1900-01-01). Same rule, Plano do Tejo.
Source: DR 19/2001 [decreto] art. 2 (vigor 1900-01-01). Same rule, Plano do Douro.
Source: DR 6/2002 [decreto] art. 2 (vigor 1900-01-01). Same rule, Plano do Sado. -/
def basinPlanInForce (start t : Date) : Prop := start ≤ t ∧ t < addYears start basinMaxYears

/-- Source: DR 17/2001 [decreto] art. 2 (vigor 1900-01-01). "Deverá ser revisto no prazo máximo de
seis anos": a revision on `rev` is timely iff it is no later than six years after `start`.
Source: DR 18/2001 [decreto] art. 2 (vigor 1900-01-01). Same rule (Tejo).
Source: DR 19/2001 [decreto] art. 2 (vigor 1900-01-01). Same rule (Douro).
Source: DR 6/2002 [decreto] art. 2 (vigor 1900-01-01). Same rule (Sado). -/
def basinRevisionTimely (start rev : Date) : Prop := rev ≤ addYears start basinRevisionYears

/-- The revision deadline always falls while the plan is still in force. -/
theorem basin_revision_before_expiry (start : Date) :
    basinPlanInForce start (addYears start basinRevisionYears) := by
  unfold basinPlanInForce addYears basinRevisionYears basinMaxYears
  constructor
  · show Date.key start ≤ Date.key { start with y := start.y + 6 }
    simp only [Date.key]; omega
  · show Date.key { start with y := start.y + 6 } < Date.key { start with y := start.y + 8 }
    simp only [Date.key]; omega

/-! ## DRR 4/2001/M (Madeira centre) -/

/-- A vote among those present. -/
structure Vote where
  favour : Nat
  against : Nat
  presidentFavour : Bool
  deriving Repr

/-- Source: DRR 4/2001/M [anexo] art. 5 n.º 4 (vigor 1900-01-01). Direcção of three (n.º 1);
"deliberações tomadas por maioria de votos" — no casting vote. -/
def dra4_5_passes (v : Vote) : Prop := v.favour + v.against ≤ 3 ∧ v.against < v.favour

/-- With all three members voting there can be no tie. -/
theorem dra4_5_no_tie_full (v : Vote) (h : v.favour + v.against = 3) : v.favour ≠ v.against := by
  omega

/-- Source: DRR 4/2001/M [anexo] art. 8 n.º 2 (vigor 1900-01-01). Conselho administrativo:
"maioria simples dos presentes, que têm de ser no mínimo dois, tendo o presidente direito a voto de
qualidade". `present` counts the members present (all present members vote). -/
def dra4_8_passes (present : Nat) (v : Vote) : Prop :=
  2 ≤ present ∧ v.favour + v.against = present ∧
    (v.against < v.favour ∨ (v.favour = v.against ∧ v.presidentFavour = true))

/-- Source: DRR 4/2001/M [anexo] art. 8 n.º 1 (vigor 1900-01-01). Ordinary meeting once a month
(extraordinary on the president's convocation): compliance over `n` months. -/
def dra4_8_monthly (count : Nat → Nat) (n : Nat) : Prop := periodicCompliant count n

/-- Source: DRR 4/2001/M [anexo] art. 8 n.º 3 (vigor 1900-01-01). Members are jointly liable for the
deliberations "salvo se houverem feito exarar em acta a sua discordância". -/
def dra4_8_liable (dissentRecorded : Bool) : Prop := dissentRecorded = false

theorem dra4_8_two_present_tie_president (p : Bool) :
    dra4_8_passes 2 ⟨1, 1, p⟩ ↔ p = true := by
  unfold dra4_8_passes; simp

theorem dra4_8_one_present_never (v : Vote) : ¬ dra4_8_passes 1 v := by
  unfold dra4_8_passes; omega

theorem dra4_8_dissent_frees (d : Bool) : ¬ dra4_8_liable d ↔ d = true := by
  unfold dra4_8_liable; cases d <;> simp

/-- Source: DRR 4/2001/M [anexo] art. 11 n.º 3 (vigor 1900-01-01). Extraordinary meeting convoked
by the president, or at the request of the majority of the `members`. -/
def dra4_11_extraordinary (members requesters : Nat) (byPresident : Bool) : Prop :=
  byPresident = true ∨ 2 * requesters > members

/-- Source: DRR 4/2001/M [anexo] art. 11 n.º 4 (vigor 1900-01-01). Convened "com, pelo menos, 15
dias de antecedência", with date, time and agenda in the notice. -/
def dra4_11_notice_ok (notice meeting : Date) (hasDateTimeAgenda : Bool) : Prop :=
  notice.toDays + 15 ≤ meeting.toDays ∧ hasDateTimeAgenda = true

/-- Source: DRR 4/2001/M [anexo] art. 11 n.º 5 (vigor 1900-01-01). Simple majority, the president
having a casting vote on a tie. -/
def dra4_11_passes (v : Vote) : Prop :=
  v.against < v.favour ∨ (v.favour = v.against ∧ v.presidentFavour = true)

/-- Exactly 15 days' notice suffices; 14 does not. -/
theorem dra4_11_notice_inclusive (n m : Date) :
    (n.toDays + 15 = m.toDays → dra4_11_notice_ok n m true) ∧
    (n.toDays + 14 = m.toDays → ¬ dra4_11_notice_ok n m true) := by
  unfold dra4_11_notice_ok
  exact ⟨fun h => ⟨by omega, rfl⟩, fun h h' => by have := h'.1; omega⟩

/-! ## DRR 2/2011/A (USIGraciosa) -/

/-- Academic level, ordered. -/
inductive Degree | none | bacharelato | licenciatura | mestrado | doutoramento
  deriving DecidableEq, Repr

def Degree.rank : Degree → Nat
  | .none => 0 | .bacharelato => 1 | .licenciatura => 2 | .mestrado => 3 | .doutoramento => 4

/-- Length of a comissão de serviço, in years (arts. 10, 11, 31). -/
def usiTermYears : Nat := 3

/-- Source: DRR 2/2011/A [anexo] art. 10 n.º 1 (vigor 1900-01-01). President of the board: "com
habilitação académica não inferior a licenciatura"; public worker or other professional (any
candidate); the experience criterion is only "preferencialmente". -/
def drr2_presidentEligible (d : Degree) : Prop := Degree.licenciatura.rank ≤ d.rank

/-- Source: DRR 2/2011/A [anexo] art. 10 n.º 1 (vigor 1900-01-01). President's comissão de serviço
"pelo período de três anos, renovável": end of the term started `start`. -/
def drr2_presidentTermEnd (start : Date) : Date := addYears start usiTermYears

/-- Source: DRR 2/2011/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). Executive members: no degree
requirement (experience only "preferencialmente"). -/
def drr2_vogalEligible (_d : Degree) : Prop := True

/-- Source: DRR 2/2011/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). Executive members' comissão de
serviço of three years, renewable: end of the term. -/
def drr2_vogalTermEnd (start : Date) : Date := addYears start usiTermYears

theorem drr2_vogal_without_degree :
    drr2_vogalEligible .bacharelato ∧ ¬ drr2_presidentEligible .bacharelato := by
  unfold drr2_vogalEligible drr2_presidentEligible Degree.rank; decide

/-- Source: DRR 2/2011/A [anexo] art. 20 n.º 2 (vigor 1900-01-01). Conselho técnico: the elected
president has the casting vote (simple majority otherwise). -/
def drr2_20_passes (v : Vote) : Prop :=
  v.against < v.favour ∨ (v.favour = v.against ∧ v.presidentFavour = true)

/-- Source: DRR 2/2011/A [anexo] art. 20 n.º 3 (vigor 1900-01-01). Ordinary meeting once a month,
convened by the president "com a antecedência mínima de cinco dias". -/
def drr2_20_notice_ok (notice meeting : Date) : Prop := notice.toDays + 5 ≤ meeting.toDays

/-- Source: DRR 2/2011/A [anexo] art. 20 n.º 3 (vigor 1900-01-01). Monthly ordinary meetings over
`n` months. -/
def drr2_20_monthly (count : Nat → Nat) (n : Nat) : Prop := periodicCompliant count n

/-- Source: DRR 2/2011/A [anexo] art. 20 n.º 4 (vigor 1900-01-01). The council may also meet on the
initiative of "pelo menos, metade dos seus membros". -/
def drr2_20_selfConvened (members initiators : Nat) : Prop := members ≤ 2 * initiators

theorem drr2_20_half_initiative_even (k : Nat) : drr2_20_selfConvened (2 * k) k := by
  unfold drr2_20_selfConvened; omega

/-- Clinical or nursing direction. -/
inductive Direction | clinical | nursing deriving DecidableEq, Repr

inductive Profession | physician | nurse | other deriving DecidableEq, Repr

/-- Source: DRR 2/2011/A [anexo] art. 31 n.º 4 (vigor 1900-01-01). Clinical director chosen "de
entre médicos", nursing director "de entre enfermeiros"; "preferencialmente com pelo menos cinco
anos de exercício" is a preference, so `yearsPractice` does not enter eligibility. -/
def drr2_31_eligible (dir : Direction) (p : Profession) (_yearsPractice : Nat) : Prop :=
  match dir with
  | .clinical => p = .physician
  | .nursing => p = .nurse

/-- Source: DRR 2/2011/A [anexo] art. 31 n.º 4 (vigor 1900-01-01). Comissão de serviço "pelo período
de três anos": end of the term. -/
def drr2_31_termEnd (start : Date) : Date := addYears start usiTermYears

theorem drr2_31_years_irrelevant (dir : Direction) (p : Profession) (a b : Nat) :
    drr2_31_eligible dir p a ↔ drr2_31_eligible dir p b := by
  cases dir <;> rfl

/-! ## DRR 7/2013/A (FRE, IRT) -/

/-- Source: DRR 7/2013/A [decreto] art. 98 n.º 2 (vigor 1900-01-01). The FRE board: a president and
two vogais. -/
def freBoardSize : Nat := 1 + 2

/-- Source: DRR 7/2013/A [decreto] art. 98 n.º 5 (vigor 1900-01-01). Part-time vogais receive "uma
gratificação de 80% do índice 100" when not holding a management post; result in units of 10⁻⁵ cent
(`scaled`), `index100` the value of index 100 in cents. -/
def freAllowance (index100 : Cents) (holdsManagementPost : Bool) : Int :=
  if holdsManagementPost then 0 else scaled index100 80000

theorem fre_allowance_zero_for_managers (x : Cents) : freAllowance x true = 0 := rfl

theorem fre_allowance_value (x : Cents) : freAllowance x false * 100 = x * 80 * 100000 := by
  unfold freAllowance scaled; simp only [Bool.false_eq_true, if_false]; omega

/-- Source: DRR 7/2013/A [decreto] art. 99 n.º 2 (vigor 1900-01-01). The board meets "pelo menos,
uma vez por semana": compliance over `n` weeks. -/
def fre_weekly (count : Nat → Nat) (n : Nat) : Prop := periodicCompliant count n

/-- Source: DRR 7/2013/A [decreto] art. 99 n.º 2 (vigor 1900-01-01). Deliberations "por maioria
simples" (no casting vote). -/
def fre_passes (v : Vote) : Prop := v.favour + v.against ≤ freBoardSize ∧ v.against < v.favour

/-- The nine islands of the Azores. -/
inductive Island
  | saoMiguel | santaMaria | terceira | graciosa | saoJorge | faial | pico | flores | corvo
  deriving DecidableEq, Repr

inductive IrtService | SIPD | SIAH | SIH deriving DecidableEq, Repr

/-- Source: DRR 7/2013/A [decreto] art. 136 n.º 2 (vigor 1900-01-01). Territorial scope of the
three decentralised inspection services of the IRT. -/
def irtCovers : IrtService → Island → Bool
  | .SIPD, .saoMiguel | .SIPD, .santaMaria => true
  | .SIAH, .terceira | .SIAH, .graciosa | .SIAH, .saoJorge => true
  | .SIH, .faial | .SIH, .pico | .SIH, .flores | .SIH, .corvo => true
  | _, _ => false

def allIslands : List Island :=
  [.saoMiguel, .santaMaria, .terceira, .graciosa, .saoJorge, .faial, .pico, .flores, .corvo]

/-- Every island is covered by exactly one service. -/
theorem irt_cover_partition :
    allIslands.all (fun i => ([IrtService.SIPD, .SIAH, .SIH].filter (irtCovers · i)).length == 1)
      = true := by decide

/-! ## DRR 9/2015/A (COA) -/

/-- Source: DRR 9/2015/A [anexo] art. 6-B n.º 2 (vigor 2025-07-15). Ethics committee: "número ímpar
de membros, que não pode ser inferior a 5, nem superior a 11". Source: DRR 9/2015/A [anexo] art. 6-B
n.º 3 (vigor 2025-07-15): at least two members external to the COA. -/
def cesComposition (members external : Nat) : Prop :=
  members % 2 = 1 ∧ 5 ≤ members ∧ members ≤ 11 ∧ 2 ≤ external ∧ external ≤ members

theorem ces_sizes (n : Nat) : (∃ e, cesComposition n e) ↔ n = 5 ∨ n = 7 ∨ n = 9 ∨ n = 11 := by
  unfold cesComposition
  constructor
  · rintro ⟨e, h1, h2, h3, _, _⟩; omega
  · intro h; exact ⟨2, by omega⟩

/-- Source: DRR 9/2015/A [anexo] art. 6-B n.º 1 (vigor 2025-07-15). Mandate of four years,
"renovável uma única vez, por igual período": `mandates` served by one member is admissible iff at
most two. -/
def cesMandatesOk (mandates : Nat) : Prop := mandates ≤ 2

def cesMandateYears : Nat := 4

theorem ces_max_service (m : Nat) (h : cesMandatesOk m) : m * cesMandateYears ≤ 8 := by
  unfold cesMandatesOk at h; unfold cesMandateYears; omega

/-- Source: DRR 9/2015/A [anexo] art. 6-B n.º 7 (vigor 2025-07-15). Opinions are not binding, except
that a clinical study "é obrigatoriamente precedida de parecer favorável da CES, sem o qual o estudo
não pode ser realizado". -/
def clinicalStudyMayProceed (favourableOpinion : Bool) : Prop := favourableOpinion = true

theorem ces_study_needs_opinion : ¬ clinicalStudyMayProceed false := by
  unfold clinicalStudyMayProceed; decide

/-- Source: DRR 9/2015/A [anexo] art. 7 n.º 1 (vigor 1900-01-01). Board of three (president and two
vogais, n.º 2), in comissão de serviço "por três anos, renovável": end of the term. -/
def coaBoardTermEnd (start : Date) : Date := addYears start 3

/-- Source: DRR 9/2015/A [anexo] art. 7 n.º 1 (vigor 1900-01-01). Board size: three members. -/
def coaBoardSize : Nat := 3

/-! ## DRR 11/2020/A -/

/-- Source: DRR 11/2020/A [anexo] art. 7 n.º 1 (vigor 2026-06-19). Mandate of three years: end of
the mandate started `start`. -/
def drr11_mandateEnd (start : Date) : Date := addYears start 3

/-- Source: DRR 11/2020/A [anexo] art. 7 n.º 1 (vigor 2026-06-19). Renewal is effective only if the
decision is communicated in writing "até 60 dias antes do termo do mandato". -/
def drr11_renewalValid (start notice : Date) (inWriting : Bool) : Prop :=
  inWriting = true ∧ notice.toDays + 60 ≤ (drr11_mandateEnd start).toDays

theorem drr11_renewal_deadline_inclusive (start n : Date)
    (h : n.toDays + 60 = (drr11_mandateEnd start).toDays) : drr11_renewalValid start n true :=
  ⟨rfl, by omega⟩

theorem drr11_renewal_late (start n : Date) (b : Bool)
    (h : (drr11_mandateEnd start).toDays < n.toDays + 60) : ¬ drr11_renewalValid start n b := by
  unfold drr11_renewalValid; omega

/-- Source: DRR 11/2020/A [anexo] art. 10 n.º 1 (vigor 2026-06-19). Ordinary meeting once a week:
compliance over `n` weeks. -/
def drr11_weekly (count : Nat → Nat) (n : Nat) : Prop := periodicCompliant count n

/-- Source: DRR 11/2020/A [anexo] art. 10 n.º 2 (vigor 2026-06-19). "Maioria dos membros do
conselho diretivo, cabendo ao presidente voto de qualidade, em caso de empate". -/
def drr11_passes (members : Nat) (v : Vote) : Prop :=
  v.favour + v.against ≤ members ∧
    (members < 2 * v.favour ∨ (v.favour = v.against ∧ v.presidentFavour = true))

/-- With five members, 2 for and 1 against (two absent) fails: absences count against. -/
theorem drr11_10_absent_blocks : ¬ drr11_passes 5 ⟨2, 1, true⟩ := by
  unfold drr11_passes; decide

/-- The casting vote also cures a 1–1 tie among five members. -/
theorem drr11_10_casting_small_tie : drr11_passes 5 ⟨1, 1, true⟩ := by
  unfold drr11_passes; decide

end Law.Acts.Varios.P2066
