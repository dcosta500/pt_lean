import Law.Common
import Law.Prazos.Counting

/-!
# DL 137/2019 (Lei orgânica da Polícia Judiciária), batch 013

## Articles formalized
* 4 n.º 4-8: duties of dealers in antiques, art, pawned goods and jewellery (fortnightly transaction lists), the
  optional extension to mere venues (n.º 5), insurers' report of car salvage by day 5 of the following month (n.º 6),
  the 20-day hold on acquired objects (n.º 7), and the coima frame 2 600 - 3 700 €, halved for negligence (n.º 8).
* 18 n.º 9-10: who heads sections and brigades, and the interim assignment to the rank immediately below
  (one year, renewable, "com o limite máximo de três").
* 23: size of the director's cabinet (2 assessores, 3 secretários) and its 20 % / 10 % supplement, no overtime pay.
* 30 n.º 2 b), c): the UNCT competence exception for electoral crimes and the 8-year threshold for transport crimes.
* 31 n.º 3 h): the UNCC competence for tax crimes above 500 000 €.
* 52, 53, 54, 55, 56: eligibility for the director-general, deputies, unit/directorate directors, other 1st-grade
  and 2nd-grade intermediate directors; the three-year commission, the 30-day renewal communication and the 90-day
  information duty with automatic cessation (52 n.º 2-4, applied by 53 n.º 2, 54 n.º 2, 55 n.º 5, 56 n.º 3).
* 57 n.º 1 and 58: base pay of the director equal to a juiz desembargador with more than five years (parameter), and
  the managers' supplement of 30/23/21/19 % of that base, paid 14 times a year.
* 63, 64, 65, 66, 67, 68: eligibility and three-year commissions for adjunto, ULIC head, GAJ coordinator, section
  coordinator and brigade chief, chefe de setor and chefe de núcleo.
* 69: renewal (30 days) and termination by denúncia with 30 / 15 days' notice; time served counts in the career.
* 76: access of the subsisting careers (DL 138/2019) to chefe de setor / núcleo.
* 78: first training course within one year of entry into force (art. 84: 2020-01-01); until then the course is
  not required.

## Modelling choices and readings
* Arts. 55 n.os 2 e 4 and 56 n.º 2: «licenciatura há mais de cinco anos» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the five years end. The
  experience «pelo mesmo período» is summed time: the caller adds the periods and gives the whole
  months and the days left over, so five years and one day are already more.
* «mais de três», «mais de cinco» and «mais de sete anos de serviço na categoria» (arts. 54-56,
  63, 64) are strict to the day, as summed time: the input has the whole months and the days left
  over, and the caller adds up the periods (`maisDeMeses`). «pelo menos» (arts. 65, 67, 68, 76)
  asks only for the whole months: "pelo menos quatro anos" = at least 48 months.
* Judgment facts ("reconhecida competência", "experiência relevante", "reconhecida capacidade
  técnica") are `Bool` inputs.
* 4 n.º 7 counts the 20 days from delivery of the lists; the objects may be disposed of from day 20 on.
* 18 n.º 10 "renovável por iguais períodos com o limite máximo de três": three periods in all (A, 3 years) or three
  renewals (B, 4 years); `interim_readings_differ`.
* 64 "coordenadores de investigação criminal ou de inspetores-chefe com mais de cinco anos": the qualifier may bind
  only the inspetores-chefe (A) or both (B); `ulic_readings_differ`. Reading A is the one consistent with art. 63
  and 54, which name a period for coordinators separately, but the text does not settle it.
* 52 n.º 3: whether a communication later than 30 days before the end prevents renewal is not said; only the lack of
  an express intention triggers cessation. `strictComm` carries both readings.
* 52 n.º 4 "com a antecedência de 90 dias" is read as at least 90 days before the end.
* 78 n.º 1 "no prazo máximo de um ano, após a entrada em vigor": deadline read as 2021-01-01 (art. 84 entry into
  force 2020-01-01 plus one year); the waiver of n.º 2 applies to appointments up to that date, under art. 67/68 and
  under art. 76 alike.
* Money in integer cents, `Rate` in milli-percent; divisions floor (the statute states no rounding).

## Notes (not findings)
* 4 n.º 7 refers to "relações a que se referem os n.os 4 e 6", but n.º 6 concerns insurers' sales, not objects
  acquired by the n.º 4 establishments: a drafting slip that changes nothing for the n.º 4 dealers.
* 4 n.º 8 sanctions "os n.os 4 a 7", which includes the permissive n.º 5; it only bites once the extension is made.
* 4 n.º 8: the negligent maximum (1 850 €) is below the intentional minimum (2 600 €) (`coima_frames_disjoint`).
* 31 n.º 3 k) cites crimes "referidos no n.º 1", but n.º 1 lists no crimes (they are in n.º 2); and the generic
  c) "Económico-financeiros" may already cover tax crimes of any value, which would make the 500 000 € threshold of
  h) idle. Both depend on classification judgments and are left as inputs.
* 55 n.º 2 names a "USIC", which art. 18 does not list (it lists the UCSI); read as the UCSI, a typo.
* 52 n.º 3 keeps the holder in "gestão corrente" after cessation for lack of intention; n.º 4 (no information 90
  days before) has no such clause.
* An outside jurist may be director nacional (52 d) but not unit director (54): `outsider_dn_not_unit_director`.
  A policy choice, not an inconsistency.

## Findings
None.

## Left out
Lists of competences (art. 4 n.º 1-3, 22, 30, 31 other than the thresholds), structure (18 n.º 1-8, 11),
annexes I, III and IV (49, 57 n.º 2-3, 67/68 n.º 2), representation allowances (59, remission).
-/

namespace Law.Acts.DL_137_2019.P013

open Law

/-! ## Article 4 -/

/-- Source: DL 137/2019 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Sectors whose establishments (physical or
electronic) must send fortnightly transaction lists to the PJ. -/
inductive Sector4 where
  | antiques | sacredArt | artworks | pawnedGoods | jewellery | goldsmith | other
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 4 n.º 4 e 5 (vigor 1900-01-01). Duty to send the fortnightly lists:
establishments of the listed sectors (exhibition, storage, manufacture, restoration or sale), or mere venues for
publicity/transactions when the duty has been extended to them (n.º 5, an act of discretion: `extended`). -/
def mustSendLists (s : Sector4) (isEstablishment extended : Bool) : Bool :=
  s != .other && (isEstablishment || extended)

/-- Source: DL 137/2019 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Insurers' deadline to report salvage sales
or stock: day 5 of the month following the sale. -/
def insurerDeadline (sale : Date) : Date :=
  if sale.m = 12 then ⟨sale.y + 1, 1, 5⟩ else ⟨sale.y, sale.m + 1, 5⟩

/-- Source: DL 137/2019 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Objects acquired by the n.º 4 establishments
may be modified or disposed of only once 20 days have elapsed from delivery of the lists (day numbers). -/
def mayDispose (deliveryDay today : Nat) : Bool := deliveryDay + 20 ≤ today

/-- Source: DL 137/2019 [decreto] art. 4 n.º 8 (vigor 1900-01-01). Coima frame (min, max) in cents for violating
n.º 4 to 7: 2 600 € - 3 700 €, both limits halved for negligence. -/
def coimaFrame (negligent : Bool) : Cents × Cents :=
  if negligent then (260000 / 2, 370000 / 2) else (260000, 370000)

/-- Source: DL 137/2019 [decreto] art. 4 n.º 8 (vigor 1900-01-01). A coima amount is lawful when inside the
frame. -/
def coimaLawful (negligent : Bool) (c : Cents) : Bool :=
  (coimaFrame negligent).1 ≤ c && c ≤ (coimaFrame negligent).2

theorem insurerDeadline_after (s : Date) (h : s.valid = true) : s < insurerDeadline s := by
  have hd : Date.daysInMonth s.y s.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  show Date.key s < Date.key (insurerDeadline s)
  unfold insurerDeadline
  split <;> simp only [Date.key] <;> omega

theorem mayDispose_monotone (d t t' : Nat) (h : t ≤ t') (hm : mayDispose d t = true) :
    mayDispose d t' = true := by
  simp only [mayDispose, decide_eq_true_eq] at *; omega

/-- The negligent frame lies wholly below the intentional one. -/
theorem coima_frames_disjoint (c : Cents) :
    ¬ (coimaLawful true c = true ∧ coimaLawful false c = true) := by
  intro ⟨h1, h2⟩
  simp only [coimaLawful, coimaFrame, if_true, Bool.false_eq_true, if_false, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  unfold Cents at *
  omega

/-! ## Article 18 n.º 9-10 and article 66 -/

/-- Ranks of the criminal investigation career, ascending. -/
inductive Rank where
  | inspector | inspectorChief | coordinator | seniorCoordinator
  deriving DecidableEq, Repr

/-- The rank immediately below (18 n.º 10). -/
def Rank.below : Rank → Option Rank
  | .inspector => none
  | .inspectorChief => some .inspector
  | .coordinator => some .inspectorChief
  | .seniorCoordinator => some .coordinator

inductive Unit18 where
  | seccao | brigade
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 18 n.º 9 (vigor 1900-01-01). Sections are directed by a coordenador de
investigação criminal, brigades headed by an inspetor-chefe. -/
def headRank : Unit18 → Rank
  | .seccao => .coordinator
  | .brigade => .inspectorChief

/-- Source: DL 137/2019 [decreto] art. 18 n.º 10 (vigor 1900-01-01). Interim assignment when the post cannot be
filled under n.º 9: by the director's despacho, to a worker of the rank immediately below, of recognised technical
capacity, after prior evaluation by the direct hierarchy and the unit's direction. -/
def interimAllowed (u : Unit18) (cannotFill : Bool) (r : Rank) (capacity evaluated : Bool) : Bool :=
  cannotFill && (headRank u).below == some r && capacity && evaluated

/-- Readings of "por um período de um ano, renovável por iguais períodos com o limite máximo de três". -/
inductive InterimReading where
  | threePeriods | threeRenewals
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 18 n.º 10 (vigor 1900-01-01). Maximum length in years of an interim
assignment under each reading. -/
def maxInterimYears : InterimReading → Nat
  | .threePeriods => 3
  | .threeRenewals => 1 + 3

theorem interim_readings_differ : maxInterimYears .threePeriods ≠ maxInterimYears .threeRenewals := by decide

/-- Source: DL 137/2019 [decreto] art. 66 n.º 1-3 (vigor 1900-01-01). Rank required for section coordination
and brigade chief (n.º 1, 2), and the substitute rank allowed under 18 n.º 10 (n.º 3: inspetor-chefe, inspetor). -/
def rank66 : Unit18 → Rank
  | .seccao => .coordinator
  | .brigade => .inspectorChief

/-- Source: DL 137/2019 [decreto] art. 66 n.º 3 (vigor 1900-01-01). Substitute ranks named in n.º 3. -/
def substitute66 : Unit18 → Rank
  | .seccao => .inspectorChief
  | .brigade => .inspector

/-- Art. 66 agrees with art. 18 n.º 9-10: same head ranks, and the n.º 3 substitutes are the rank immediately
below. -/
theorem art66_consistent_with_18 (u : Unit18) :
    rank66 u = headRank u ∧ (headRank u).below = some (substitute66 u) := by
  cases u <;> decide

/-! ## Article 23 -/

/-- Source: DL 137/2019 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The director's cabinet has at most two
assessores and three secretaries. -/
def cabinetValid (assessores secretarios : Nat) : Bool := assessores ≤ 2 && secretarios ≤ 3

inductive CabinetRole where
  | assessor | secretary
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Supplement rate (milli-percent of base pay):
20 % for assessores, 10 % for personal secretaries. -/
def cabinetRate : CabinetRole → Rate
  | .assessor => 20000
  | .secretary => 10000

/-- Source: DL 137/2019 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Monthly cabinet pay over base: supplement
and no pay for overtime, whatever the overtime hours. -/
def cabinetExtra (role : CabinetRole) (base : Cents) (_overtimeHours : Nat) : Cents :=
  base * cabinetRate role / 100000

theorem cabinet_overtime_irrelevant (r : CabinetRole) (b : Cents) (h h' : Nat) :
    cabinetExtra r b h = cabinetExtra r b h' := rfl

/-! ## Articles 30 and 31 (competence thresholds) -/

/-- Crimes relevant to the threshold clauses of art. 30 n.º 2 b), c) and 31 n.º 3 h). -/
inductive Crime where
  | stateSecurity (electoral : Bool)
  /-- capture of or attack on the safety of transport, with the abstract maximum penalty in years -/
  | transport (maxPenaltyYears : Nat)
  /-- tax crime with its value in cents -/
  | tax (value : Cents)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 30 n.º 2 b) e c) (vigor 2023-02-15). UNCT competence: crimes against State
security except those concerning the electoral process; transport crimes punishable, in the abstract, with 8 years
or more; or crimes attributed to it by the director (`assigned`). -/
def unctCompetent (c : Crime) (assigned : Bool) : Bool :=
  assigned ||
  match c with
  | .stateSecurity electoral => !electoral
  | .transport y => 8 ≤ y
  | _ => false

/-- Source: DL 137/2019 [decreto] art. 31 n.º 3 h) (vigor 1900-01-01). UNCC competence for tax crimes worth
more than 500 000 € (strictly), or crimes attributed by the director, or tax crimes classified as
"económico-financeiros" under c) (`econFin`, a judgment). -/
def unccCompetent (c : Crime) (assigned econFin : Bool) : Bool :=
  assigned || econFin ||
  match c with
  | .tax v => 50000000 < v
  | _ => false

theorem unct_electoral_excluded : unctCompetent (.stateSecurity true) false = false := rfl

theorem unct_transport_cliff : unctCompetent (.transport 7) false = false ∧
    unctCompetent (.transport 8) false = true := by decide

theorem uncc_exact_threshold_excluded : unccCompetent (.tax 50000000) false false = false := by decide

/-! ## Articles 52-56: managers -/

/-- Professional background of a candidate; `months` are the whole months of service in the
category and `days` the days left over beyond them. -/
inductive Background where
  | judge | prosecutor | seniorCoordinator
  | coordinator (months days : Nat)
  | inspectorChief (months days : Nat)
  | other
  deriving DecidableEq, Repr

/-- Academic route of 52/53 n.º 1 d): a five-year licenciatura, or a shorter one complemented by a master's or
doctorate (Portuguese or recognised). -/
structure Degree where
  /-- holds a licenciatura of the required field (Direito for art. 52, "adequada" for art. 53) -/
  field : Bool
  fiveYear : Bool
  postgrad : Bool
  deriving DecidableEq, Repr

def Degree.ok (d : Degree) : Bool := d.field && (d.fiveYear || d.postgrad)

def isMagistrateOrSenior : Background → Bool
  | .judge | .prosecutor | .seniorCoordinator => true
  | _ => false

/-- Source: DL 137/2019 [decreto] art. 52 n.º 1 (vigor 1900-01-01). Eligibility for director nacional: judges,
prosecutors, senior coordinators, or holders of a law degree (five years, or shorter plus master's/doctorate) with
recognised competence, aptitude, experience and training (`competent`), in or outside public administration. -/
def eligibleDN (b : Background) (d : Degree) (competent : Bool) : Bool :=
  isMagistrateOrSenior b || (d.ok && competent)

/-- Source: DL 137/2019 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Eligibility for director nacional-adjunto:
as for the director but with an "adequate" degree (`d.field`) and recognised competence and experience. -/
def eligibleDeputy (b : Background) (d : Degree) (competent : Bool) : Bool :=
  isMagistrateOrSenior b || (d.ok && competent)

/-- Summed time of more than `limit` months. `months` are all the whole months in the sum, and
`days` what is left over, less than a month. -/
def maisDeMeses (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: DL 137/2019 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Eligibility for director of a national
criminal investigation unit or directorate: magistrates, senior coordinators, or coordinators with more than five
years in the category. -/
def eligibleUnitDirector : Background → Bool
  | .coordinator m d => maisDeMeses 60 m d
  | b => isMagistrateOrSenior b

/-- Groups of 1st-grade intermediate directors in art. 55. -/
inductive Group55 where
  /-- n.º 1: UIF, UPAT, UIC, UCI, GRA -/
  | investigative
  /-- n.º 2: IPJCC, "USIC" (read UCSI), UAS, LPC, UPFC, UPTI -/
  | technical
  /-- n.º 3: DS-DI -/
  | discipline
  /-- n.º 4: DS-GFP, DS-GAP, DS-ID, DS-PQA -/
  | management
  deriving DecidableEq, Repr

/-- A permanent public employee with a licenciatura held for more than five years and relevant experience for the
same period (55 n.º 2 and 4). -/
structure CivilServant where
  permanent : Bool
  degreeSince : Date
  today : Date
  /-- whole months of the summed periods of relevant experience, and the days left over -/
  relevantExperienceMonths : Nat
  relevantExperienceDays : Nat
  deriving DecidableEq, Repr

/-- Summed experience of more than five years. -/
def experienceOverFiveYears (months days : Nat) : Bool := maisDeMeses 60 months days

def CivilServant.qualified (c : CivilServant) : Bool :=
  c.permanent && decide (Law.Prazos.addMonths c.degreeSince 60 < c.today) &&
    experienceOverFiveYears c.relevantExperienceMonths c.relevantExperienceDays

/-- Source: DL 137/2019 [decreto] art. 55 n.º 1-4 (vigor 1900-01-01). Eligibility for the other 1st-grade
intermediate directors, by group. -/
def eligible55 (g : Group55) (b : Background) (c : CivilServant) : Bool :=
  let coordOK := match b with
    | .seniorCoordinator => true
    | .coordinator m d => maisDeMeses 60 m d
    | _ => false
  match g with
  | .investigative => coordOK
  | .technical => coordOK || c.qualified
  | .discipline => b == .judge || b == .prosecutor
  | .management => b == .seniorCoordinator || c.qualified

/-- Source: DL 137/2019 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Eligibility for subdirector of a directorate
or director of a criminal investigation department: senior coordinators, or coordinators with more than three years
in the category. -/
def eligibleSubdirector : Background → Bool
  | .seniorCoordinator => true
  | .coordinator m d => maisDeMeses 36 m d
  | _ => false

/-- Source: DL 137/2019 [decreto] art. 56 n.º 2 (vigor 1900-01-01). Eligibility for chefe de área: PJ workers
with a licenciatura held for more than five years and relevant experience for the same period. -/
def eligibleAreaHead (pjWorker : Bool) (degreeSince today : Date)
    (experienceMonths experienceDays : Nat) : Bool :=
  pjWorker && decide (Law.Prazos.addMonths degreeSince 60 < today) &&
    experienceOverFiveYears experienceMonths experienceDays

/-- Degree of 10 January 2021 and five years and a day of experience: eligible from 11 January
2026 on. -/
example : [10, 11].map (fun d => eligibleAreaHead true ⟨2021, 1, 10⟩ ⟨2026, 1, d⟩ 60 1) =
    [false, true] := by
  decide

/-- A coordinator with exactly five years in the category may head a department (56) but not a unit (54). -/
theorem coordinator_five_years_gap :
    eligibleSubdirector (.coordinator 60 0) = true ∧
      eligibleUnitDirector (.coordinator 60 0) = false := by decide

/-- Five years and twenty days in the category are more than five years (arts. 54 and 55), three
years and twenty days more than three (art. 56). -/
example : eligibleUnitDirector (.coordinator 60 20) = true ∧
    eligibleSubdirector (.coordinator 36 20) = true ∧
    eligibleSubdirector (.coordinator 36 0) = false := by decide

/-- An outside jurist can be director nacional but not director of a national unit. -/
theorem outsider_dn_not_unit_director :
    eligibleDN .other ⟨true, true, false⟩ true = true ∧ eligibleUnitDirector .other = false := by decide

/-- Source: DL 137/2019 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Length in years of the commission of
service, renewable for equal periods; applied to 53-56 by 53 n.º 2, 54 n.º 2, 55 n.º 5 and 56 n.º 3. -/
def commissionYears52 : Nat := 3

/-- Facts at the end of a commission under 52 n.º 3-4. `daysBefore` fields count days before the term. -/
structure RenewalFacts where
  /-- days before the term the competent entity was informed of it (n.º 4); `none` if never -/
  infoDaysBefore : Option Nat
  /-- the minister expressly stated the intention to renew (n.º 3) -/
  intentExpressed : Bool
  /-- days before the term the renewal was communicated to the holder (n.º 3); `none` if never -/
  commDaysBefore : Option Nat
  deriving DecidableEq, Repr

def atLeast (k : Nat) : Option Nat → Bool
  | some d => k ≤ d
  | none => false

/-- Source: DL 137/2019 [decreto] art. 52 n.º 3 e 4 (vigor 1900-01-01). The commission is renewed only if the
competent entity was informed at least 90 days ahead (n.º 4) and the minister expressly stated the intention to
renew (n.º 3); under the strict reading the communication to the holder at least 30 days ahead is also required. -/
def renewed52 (strictComm : Bool) (f : RenewalFacts) : Bool :=
  atLeast 90 f.infoDaysBefore && f.intentExpressed && (!strictComm || atLeast 30 f.commDaysBefore)

/-- Source: DL 137/2019 [decreto] art. 52 n.º 3 (vigor 1900-01-01). After cessation for lack of an express
intention to renew, the holder stays in current management until the successor is appointed; n.º 4 gives no such
rule when cessation is due to the missing 90-day information. -/
def staysInCurrentManagement (f : RenewalFacts) : Bool :=
  atLeast 90 f.infoDaysBefore && !f.intentExpressed

/-- Even with an express intention and timely communication, missing the 90-day information ends the commission. -/
theorem info_duty_independent (s : Bool) :
    renewed52 s ⟨some 60, true, some 45⟩ = false := by cases s <;> decide

/-- The two readings of the 30-day communication differ exactly when it was late or missing. -/
theorem comm_readings_differ :
    renewed52 false ⟨some 120, true, some 10⟩ = true ∧ renewed52 true ⟨some 120, true, some 10⟩ = false := by
  decide

/-! ## Articles 57 and 58: pay -/

/-- Grades of management posts. -/
inductive Grade where
  | sup1 | sup2 | int1 | int2
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 57 n.º 1 (vigor 1900-01-01). The director's monthly base pay equals that
of a juiz desembargador with more than five years (`desembargadorPay`, set outside this act). -/
def dnBasePay (desembargadorPay : Cents) : Cents := desembargadorPay

/-- Source: DL 137/2019 [decreto] art. 58 n.º 1 (vigor 2023-12-30). Supplement rates (milli-percent of the
director's base pay): 30 %, 23 %, 21 %, 19 %. -/
def supplementRate : Grade → Rate
  | .sup1 => 30000
  | .sup2 => 23000
  | .int1 => 21000
  | .int2 => 19000

/-- Source: DL 137/2019 [decreto] art. 58 n.º 1 e 2 (vigor 2023-12-30) and art. 57 n.º 1 (vigor 1900-01-01).
Monthly supplement, indexed to the director's base pay. -/
def monthlySupplement (g : Grade) (desembargadorPay : Cents) : Cents :=
  dnBasePay desembargadorPay * supplementRate g / 100000

/-- Source: DL 137/2019 [decreto] art. 58 n.º 2 (vigor 2023-12-30). Paid in 14 monthly instalments a year. -/
def annualSupplement (g : Grade) (desembargadorPay : Cents) : Cents :=
  14 * monthlySupplement g desembargadorPay

def Grade.level : Grade → Nat
  | .sup1 => 3 | .sup2 => 2 | .int1 => 1 | .int2 => 0

theorem supplementRate_strictly_ordered (g h : Grade) (hl : g.level < h.level) :
    supplementRate g < supplementRate h := by
  cases g <;> cases h <;> simp_all [Grade.level, supplementRate]

/-- The supplement does not depend on the post holder's own base pay, only on the director's. -/
theorem supplement_monotone_in_reference (g : Grade) (p q : Cents) (h : p ≤ q) :
    monthlySupplement g p ≤ monthlySupplement g q := by
  unfold monthlySupplement dnBasePay
  have : 0 ≤ supplementRate g := by cases g <;> decide
  exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_right h this)

/-! ## Articles 63-69: coordination and chief posts -/

/-- Source: DL 137/2019 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Eligibility for adjunto of a national unit
director: senior coordinators, coordinators with more than three years, inspetores-chefes with more than seven
years in the category. -/
def eligibleAdjunto : Background → Bool
  | .seniorCoordinator => true
  | .coordinator m d => maisDeMeses 36 m d
  | .inspectorChief m d => maisDeMeses 84 m d
  | _ => false

/-- A coordinator with three years and twenty days, or an inspetor-chefe with seven years and
twenty days, may be adjunto; with seven years to the day the inspetor-chefe may not. -/
example : eligibleAdjunto (.coordinator 36 20) = true ∧
    eligibleAdjunto (.inspectorChief 84 20) = true ∧
    eligibleAdjunto (.inspectorChief 84 0) = false := by decide

/-- Readings of the qualifier "com mais de cinco anos de serviço na categoria" in art. 64. -/
inductive UlicReading where
  /-- binds only the inspetores-chefe -/
  | lastOnly
  /-- binds coordinators and inspetores-chefe -/
  | both
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 64 (vigor 1900-01-01). Eligibility for head of a local criminal
investigation unit: senior coordinators, coordinators, or inspetores-chefe with more than five years. -/
def eligibleUlicHead (r : UlicReading) : Background → Bool
  | .seniorCoordinator => true
  | .coordinator m d => r == .lastOnly || maisDeMeses 60 m d
  | .inspectorChief m d => maisDeMeses 60 m d
  | _ => false

example : eligibleUlicHead .lastOnly (.inspectorChief 60 20) = true ∧
    eligibleUlicHead .both (.coordinator 60 20) = true := by decide

theorem ulic_readings_differ :
    eligibleUlicHead .lastOnly (.coordinator 24 0) = true ∧
    eligibleUlicHead .both (.coordinator 24 0) = false := by decide

/-- Under reading A, an ULIC head may be a coordinator too junior to be adjunto (art. 63). -/
theorem ulic_lastOnly_below_adjunto :
    eligibleUlicHead .lastOnly (.coordinator 0 0) = true ∧
      eligibleAdjunto (.coordinator 0 0) = false := by decide

/-- Source: DL 137/2019 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Eligibility for GAJ coordinator: a jurist with
a permanent public employment relationship and at least six years of qualified experience in public-law
consultancy. -/
def eligibleGajCoordinator (jurist permanent : Bool) (experienceMonths : Nat) : Bool :=
  jurist && permanent && 72 ≤ experienceMonths

/-- Source: DL 137/2019 [decreto] art. 63 n.º 1, art. 64, art. 65 n.º 1, art. 66 n.º 1 e 2, art. 67 n.º 1 and
art. 68 n.º 1 (vigor 1900-01-01). Commission of service of three years, renewable for equal periods. -/
def commissionYears63to68 : Nat := 3

/-- Careers relevant to chefe de setor / núcleo. -/
inductive Career where
  | scientificPolice | security | seniorTechnician | technicalAssistant
  /-- subsisting careers (DL 138/2019 art. 97) -/
  | specialistSenior | specialist | specialistAdjunct | specialistAuxiliary
  | other
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 84 (vigor 1900-01-01). Entry into force of the decree-law. -/
def entryIntoForce : Date := ⟨2020, 1, 1⟩

/-- Source: DL 137/2019 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Deadline for the first IPJCC training course:
one year after entry into force. -/
def firstCourseDeadline : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DL 137/2019 [decreto] art. 78 n.º 2 (vigor 1900-01-01). The course requirement (67/68 n.º 1 b),
76 b)) is met if the worker holds the course, or the appointment is made up to the first-course deadline. -/
def courseOK (hasCourse : Bool) (appointment : Date) : Bool :=
  hasCourse || decide (appointment ≤ firstCourseDeadline)

/-- Source: DL 137/2019 [decreto] art. 67 n.º 1 (vigor 1900-01-01) and art. 76 n.º 1 (vigor 1900-01-01).
Eligibility for chefe de setor: at least four years in the career of scientific police specialist, security or
senior technician (67), or in a subsisting specialist career (76), and the IPJCC course. -/
def eligibleSectorHead (c : Career) (months : Nat) (hasCourse : Bool) (appointment : Date) : Bool :=
  let careerOK := match c with
    | .scientificPolice | .security | .seniorTechnician => true
    | .specialistSenior | .specialist | .specialistAdjunct | .specialistAuxiliary => true
    | _ => false
  careerOK && 48 ≤ months && courseOK hasCourse appointment

/-- Source: DL 137/2019 [decreto] art. 68 n.º 1 (vigor 1900-01-01) and art. 76 n.º 2 (vigor 1900-01-01).
Eligibility for chefe de núcleo: at least three years in the career of scientific police specialist, security or
technical assistant (68), or as especialista adjunto / auxiliar (76), and the IPJCC course. -/
def eligibleNucleusHead (c : Career) (months : Nat) (hasCourse : Bool) (appointment : Date) : Bool :=
  let careerOK := match c with
    | .scientificPolice | .security | .technicalAssistant => true
    | .specialistAdjunct | .specialistAuxiliary => true
    | _ => false
  careerOK && 36 ≤ months && courseOK hasCourse appointment

theorem firstCourseDeadline_eq : firstCourseDeadline = ⟨2021, 1, 1⟩ := rfl

/-- After the deadline the course is required, whether or not a course was actually held. -/
theorem course_required_after_deadline (c : Career) (m : Nat) :
    eligibleSectorHead c m false ⟨2021, 1, 2⟩ = false ∧ eligibleNucleusHead c m false ⟨2021, 1, 2⟩ = false := by
  have h : courseOK false ⟨2021, 1, 2⟩ = false := by decide
  simp [eligibleSectorHead, eligibleNucleusHead, h]

/-- Senior specialists (subsisting career) may head a sector but not a nucleus. -/
theorem senior_specialist_sector_only :
    eligibleSectorHead .specialistSenior 60 true ⟨2024, 1, 1⟩ = true ∧
    eligibleNucleusHead .specialistSenior 60 true ⟨2024, 1, 1⟩ = false := by decide

/-- Source: DL 137/2019 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Commissions under 63-68 are renewed only if
the intention to renew was expressly stated (communicated at least 30 days before the term under the strict
reading); otherwise they end automatically and the holder stays in current management. No 90-day duty applies. -/
def renewed69 (strictComm : Bool) (intentExpressed : Bool) (commDaysBefore : Option Nat) : Bool :=
  intentExpressed && (!strictComm || atLeast 30 commDaysBefore)

inductive Initiative where
  | director | holder
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 69 n.º 2 (vigor 1900-01-01). Notice period of the denúncia by the
director: 30 days on his own initiative, 15 days at the holder's request. -/
def denunciaNotice : Initiative → Nat
  | .director => 30
  | .holder => 15

/-- Source: DL 137/2019 [decreto] art. 69 n.º 2 (vigor 1900-01-01). Day on which the commission ends after a
denúncia given on day `d`. -/
def denunciaEnd (i : Initiative) (d : Nat) : Nat := d + denunciaNotice i

/-- Source: DL 137/2019 [decreto] art. 69 n.º 3 (vigor 1900-01-01). On return, time served in the post counts in
the career and category. -/
def careerTimeOnReturn (priorMonths commissionMonths : Nat) : Nat := priorMonths + commissionMonths

/-- Art. 69 lacks the 90-day information duty of art. 52 n.º 4: same facts, different outcome. -/
theorem art69_vs_art52 :
    renewed69 true true (some 45) = true ∧ renewed52 true ⟨none, true, some 45⟩ = false := by decide

end Law.Acts.DL_137_2019.P013
