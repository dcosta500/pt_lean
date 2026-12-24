import Law.Common
import Law.Prazos.Auxiliares
import Law.Profissoes.Ordens

/-!
# Lei 159/2015 (Estatuto da Ordem dos Biólogos, adapted to Lei 2/2013) — batch 014:
# [decreto] arts. 3, 6; [anexo2] arts. 10, 21, 24, 25, 26, 31, 37, 38, 39, 46-B, 46-D, 59, 60, 65, 70, 73, 76,
# 79, 80, 81, 83, 84

## Articles formalized (all 24; nothing is triaged)
* decreto art. 6: entry into force 30 days after publication (2015-09-18) = 2015-10-18.
* decreto art. 3: running mandates keep their initial length (n.º 1); old regulations stay in force until replaced, as
  far as not contrary to Lei 2/2013 / the Statute (n.º 2); contrary provisions lapse unless amended within 180 days of
  entry into force, i.e. by 2016-04-15 (n.º 3); the mandate limit of executive organs counts only mandates of organs
  elected after entry into force (n.º 4).
* art. 10: identification of the professional organisation in the recognition request, or within 60 days when the fact
  occurs after the request.
* art. 21: the duties towards the Order; f) (fees) and g) (communicate changes within 30 business days) as decidable
  conditions, the others as named judgments.
* art. 24: eligibility (effective or ex-effective honorary member, inscription in force, full rights; 10 years for the
  bastonário), incompatibilities (n.ºs 3–5), the 40 % gender rule with its 20 % exception.
* art. 25 (+ decreto art. 3 n.º 4): 4-year mandates, renewable once for the same functions.
* art. 26: candidacies 60 days before the election, 50 / 20 subscribers for national / regional organs.
* art. 31: resignation or suspension of mandate on force majeure, suspension ≤ 6 months.
* arts. 37, 38, 39: extraordinary assembly (10 % of members may ask), 30 days' notice, proxies (≤ 5 per member
  present), absolute majority of the votes validly cast.
* arts. 46-B, 46-D: conselho de supervisão 2 / 2 / 1 voting members + the provedor without vote; co-optation by
  absolute majority; majority of votes cast.
* arts. 59, 60: referendum proposals signed by ≥ 3 % cannot be amended; binding-referendum rule (identical to
  `Law.Profissoes.Ordens.binding`); dissolution needs 2/3 of the registered members.
* art. 65: equiparation of EU/EEA professional organisations to "sociedades de biólogos".
* art. 70: suspension of disciplinary proceedings for a criminal prejudicial question, at most one year.
* art. 73: prescription (3 years or the longer criminal period; start by type of infraction; one year from knowledge
  without proceedings; suspension, with the 2-year cap of n.º 7; interruption).
* art. 76: proceedings against the bastonário or a member of the conselho deontológico only by AG absolute majority.
* arts. 79, 80, 81, 83, 84: the sanction scale and its grounds, removal from office, interdiction for free provision of
  services, mitigating / aggravating circumstances, accessory sanctions, suspension of sanctions, public hearing and
  2/3 majority for suspensions over two years.

## Modelling choices and readings
* Periods in days are calendar days by `Date.toDays` ("a contar" from day `t`: met by an act on a day `≤ t + k`); years
  and months are added on the calendar (`addYears`, `addMonths`, day clamped to the month's length). Art. 21 g) counts
  business days: Monday–Friday that are not holidays (the holiday calendar is an input).
* decreto art. 3 n.º 4 "eleitos após a entrada em vigor": an election held on or after 2015-10-18.
* art. 25 "só podem ser renovados por uma vez, para as mesmas funções": at most two mandates in the same functions
  (consecutive or not); for non-executive organs decreto art. 3 n.º 4 does not exempt earlier mandates, so they count.
* art. 24 n.º 6: `w` members of one sex on a list of `n`; the exception holds when the less represented sex is below
  20 % of the electorate.
* art. 39 n.º 4, art. 76 n.º 3: "maioria absoluta" of the votes validly cast (2·yes > yes + no).
* art. 46-B n.º 1 c): absolute majority of the four members of a) and b), i.e. at least three.
* art. 73: `suspDays` is the suspension accrued within the current period (after the last interruption); the b)
  suspension is capped at two calendar years from its start (n.º 7).
* art. 79: suspension lengths in whole months: c) 1..6, d) 6..24, e) 24..120.
* art. 83 "inferiores à suspensão do exercício da atividade profissional até dois anos" has two readings (see
  `Art83Reading`): A — the reference is alínea d) (six months to two years), so a), b), c) are suspendable;
  B — any suspension shorter than two years is suspendable. They differ exactly on alínea d) suspensions under 24
  months (`art83_readings_differ`).

## Findings
* `art84_free_provision_not_guarded_if_separate_sanction`: depends on the reading. Art. 84 n.os 1
  and 2 require a public hearing and a two-thirds majority for «sanções de suspensão» of more than
  two years. For professionals in free provision of services, art. 79 n.º 8 says that the
  sanctions of n.os 4 to 6 «assumem a forma de interdição temporária ou definitiva do exercício da
  atividade profissional». If the interdiction is another sanction, art. 84 does not name it in
  its paragraphs, and a definitive one, or a temporary one of more than two years, can be imposed
  without either safeguard. If it is only the form that the same suspension takes, art. 84 applies
  and there is no gap; the words of art. 79 n.º 8 support this, and so does the epigraph of
  art. 84, «Aplicação das sanções de suspensão e interdição definitiva do exercício da atividade
  profissional».

## Notes (not findings)
* art. 70 n.º 4 says «Decorrido o prazo fixado nos termos do n.º 3», but the period is fixed under n.º 2 (n.º 3 only
  refers back to it): a drafting slip; encoded with the n.º 2 period.
* art. 79 n.º 7 speaks of the «assembleia representativa», an organ the Order does not have (art. 23); the rule
  ("sem dependência de deliberação") does not depend on it.
* art. 79: the c)/d) and d)/e) ranges share their end points (6 and 24 months) (`art79_ranges_overlap`).
* art. 79 n.º 8 allows a definitive interdiction for free-provision professionals although the scale for members tops
  out at 10 years of suspension.
* art. 80: the mitigating circumstance a) (more than 5 years of practice "seguidos ou interpolados" without sanction)
  can coexist with reincidence (`art80_mitigating_and_reincidence`); grading is holistic.
* decreto art. 3: n.º 2 already keeps contrary provisions out of force, so the n.º 3 caducity only formalises their end
  (`art3_contrary_never_applies`).
* arts. 26/38: candidacies close 60 days before the election, while the convocation of the electoral assembly needs only
  30 days' notice (art. 27, not in this batch, fixes elections by the end of March).

## Left out
The descriptive duties of art. 21 a)–e) beyond named inputs, the formal contents of candidacies,
proxies and convocations (Bool inputs), art. 70 n.ºs 1, 3, 5, 6 (independence of liabilities,
communications), art. 76 n.ºs 1–2, art. 80 n.º 1 (holistic weighting). Lei 9/2009 and Lei 2/2013
are cited as inputs, not expanded.
-/

namespace Law.Acts.Lei_159_2015.P014

open Law
open Law.Prazos (dentroDeDiasUteis semFeriados)

/-! ## Calendar helpers -/

/-- Act on `act` happens no later than `k` calendar days after `start`. -/
def withinDays (start act : Date) (k : Nat) : Bool := act.toDays ≤ start.toDays + k

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Decreto arts. 6 and 3 — entry into force and transitional rules -/

/-- Source: Lei 159/2015 [decreto] art. 6 (vigor 1900-01-01). Published in DR n.º 183/2015 of 2015-09-18; in force
30 days after publication. -/
def publication : Date := ⟨2015, 9, 18⟩

/-- Source: Lei 159/2015 [decreto] art. 6 (vigor 1900-01-01). Entry into force: publication + 30 days. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 10, 18⟩ := by decide +kernel

/-- Source: Lei 159/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Contrary regulations must be amended within 180
days of entry into force. -/
def art3_amendDeadline : Date := entryIntoForce.addDays 180

theorem art3_amendDeadline_eq : art3_amendDeadline = ⟨2016, 4, 15⟩ := by decide +kernel

/-- Source: Lei 159/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). An old regulation provision stays applicable until
replaced, and only insofar as it is not contrary to Lei 2/2013 or the Statute. -/
def art3_oldProvisionApplies (replaced contrary : Bool) : Bool := !replaced && !contrary

/-- Source: Lei 159/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). A contrary provision lapses ("caducidade") on
`today` if it was not amended by the 180-day deadline. -/
def art3_lapsed (contrary : Bool) (amendedOn : Option Date) (today : Date) : Bool :=
  let amendedInTime := match amendedOn with
    | some d => decide (d ≤ art3_amendDeadline)
    | none => false
  contrary && !amendedInTime && decide (art3_amendDeadline < today)

theorem art3_contrary_never_applies (r : Bool) : art3_oldProvisionApplies r true = false := by
  cases r <;> rfl

/-- Source: Lei 159/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01); [anexo2] art. 25 (vigor 1900-01-01). End of a
mandate: mandates running on entry into force keep their initial length; new ones last four years. -/
def art3_mandateEnd (start : Date) (initialYears : Nat) : Date :=
  if start < entryIntoForce then addYears start initialYears else addYears start 4

/-- Source: Lei 159/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Whether a past mandate counts for the mandate limit:
for executive organs only mandates of organs elected on or after entry into force count. -/
def art3_countsForLimit (executiveOrgan : Bool) (electedOn : Date) : Bool :=
  !executiveOrgan || decide (entryIntoForce ≤ electedOn)

/-! ## Art. 25 — duration and renewal of mandates -/

/-- Source: Lei 159/2015 [anexo2] art. 25 (vigor 1900-01-01). Mandates last four years. -/
def mandateYears : Nat := 4

/-- Source: Lei 159/2015 [anexo2] art. 25 (vigor 1900-01-01); [decreto] art. 3 n.º 4 (vigor 1900-01-01). A member may
be elected for the same functions if at most one earlier mandate in those functions counts (renewal only once).
`priorSameFunction` lists the election dates of earlier mandates in the same functions. -/
def art25_mayBeElected (executiveOrgan : Bool) (priorSameFunction : List Date) : Bool :=
  (priorSameFunction.filter (art3_countsForLimit executiveOrgan)).length ≤ 1

/-- Transitional asymmetry: two pre-2015 mandates bar a non-executive member but not an executive one. -/
theorem art25_transitional_asymmetry :
    art25_mayBeElected true [⟨2008, 3, 1⟩, ⟨2012, 3, 1⟩] = true ∧
    art25_mayBeElected false [⟨2008, 3, 1⟩, ⟨2012, 3, 1⟩] = false := by decide

/-- After entry into force, two mandates in the same functions always bar a third. -/
theorem art25_third_mandate_barred (e : Bool) (a b : Date) (ha : entryIntoForce ≤ a) (hb : entryIntoForce ≤ b) :
    art25_mayBeElected e [a, b] = false := by
  cases e <;> simp [art25_mayBeElected, art3_countsForLimit, List.filter, ha, hb]

/-! ## Art. 10 — establishment -/

/-- Source: Lei 159/2015 [anexo2] art. 10 n.ºs 2–3 (vigor 2024-03-01). A professional who works within a professional
organisation in the home State must identify it in the recognition request (art. 47 Lei 9/2009); if that fact occurs
after the request, the organisation must be identified to the Order within 60 days. -/
def art10_identificationOk (worksInOrganisation : Bool) (factDate requestDate : Date) (identifiedInRequest : Bool)
    (identifiedOn : Option Date) : Bool :=
  if !worksInOrganisation then true
  else if factDate ≤ requestDate then identifiedInRequest
  else match identifiedOn with
    | some d => withinDays factDate d 60
    | none => false

/-! ## Art. 21 — duties towards the Order -/

/-- Source: Lei 159/2015 [anexo2] art. 21 g) (vigor 1900-01-01). A change of domicile or other relevant professional
change must be communicated within 30 business days. -/
def changeTimely21g (change communicated : Date) (holiday : Date → Bool) : Bool :=
  decide (change.toDays ≤ communicated.toDays) &&
    dentroDeDiasUteis (semFeriados holiday) change 30 communicated

/-- Changed on Friday, 9 January 2026: the last day is Friday, 20 February, and Saturday is late. -/
example : [20, 21].map (fun d => changeTimely21g ⟨2026, 1, 9⟩ ⟨2026, 2, d⟩ fun _ => false) =
    [true, false] := by decide +kernel

/-- Six calendar weeks without holidays are exactly 30 business days: still in time. -/
theorem art21_g_six_weeks : changeTimely21g ⟨2025, 1, 6⟩ ⟨2025, 2, 17⟩ (fun _ => false) = true ∧
    changeTimely21g ⟨2025, 1, 6⟩ ⟨2025, 2, 18⟩ (fun _ => false) = false := by decide

/-- Source: Lei 159/2015 [anexo2] art. 21 a)–g) (vigor 1900-01-01). Compliance with the duties towards the Order;
a)–e) are judgments, f) is "fees and other sums paid", g) the 30-business-day communication. -/
def art21_compliant (prestige rules respectOrgans dedication participation feesPaid : Bool)
    (communicationTimely : Bool) : Bool :=
  prestige && rules && respectOrgans && dedication && participation && feesPaid && communicationTimely

/-! ## Art. 24 — eligibility -/

inductive MemberKind | effective | honoraryExEffective | honoraryOnly | other
  deriving DecidableEq, Repr

inductive OfficeKind | bastonario | otherOffice
  deriving DecidableEq, Repr

inductive Function | executive | disciplinary | fiscal | supervision | otherFunction
  deriving DecidableEq, Repr

structure Candidate where
  kind : MemberKind
  inscriptionInForce : Bool
  fullRights : Bool
  yearsInscribed : Nat
  /-- offices already held / sought in organs of the Order in the same mandate (besides this one) -/
  otherOfficesSameMandate : Nat
  /-- functions held in other organs (n.º 3) -/
  otherFunctions : List Function
  publicServiceManager : Bool
  /-- "manifesto conflito de interesses" (n.º 5), incl. the listed union/employer/higher-education posts -/
  manifestConflict : Bool
  deriving Repr

def Function.restricted : Function → Bool
  | .otherFunction => false
  | _ => true

/-- Source: Lei 159/2015 [anexo2] art. 24 n.ºs 1–5 (vigor 2024-03-01). Eligibility for an office with function `f`:
effective member or honorary ex-effective member, inscription in force, full rights; 10 years' inscription for the
bastonário; executive, disciplinary, fiscal and supervisory functions mutually incompatible; no two offices in the
same mandate; no public-service management post or manifest conflict of interest. -/
def art24_eligible (c : Candidate) (o : OfficeKind) (f : Function) : Bool :=
  (c.kind == .effective || c.kind == .honoraryExEffective) && c.inscriptionInForce && c.fullRights &&
  (o != .bastonario || decide (10 ≤ c.yearsInscribed)) &&
  (!f.restricted || c.otherFunctions.all fun g => !g.restricted || g == f) &&
  c.otherOfficesSameMandate == 0 && !c.publicServiceManager && !c.manifestConflict

/-- Source: Lei 159/2015 [anexo2] art. 24 n.º 6 (vigor 2024-03-01). A list of `n` candidates with `w` of one sex: each
sex at least 40 %, unless the less represented sex is below 20 % of the electorate (`lessRep` of `electorate`). -/
def art24_genderOk (n w electorate lessRep : Nat) : Bool :=
  decide (100 * lessRep < 20 * electorate) || (decide (w ≤ n) && decide (5 * w ≥ 2 * n) && decide (5 * (n - w) ≥ 2 * n))

/-- Without the exception, the rule is `Law.Profissoes.Ordens.genderOk`. -/
theorem art24_gender_eq_ordens (n w e l : Nat) (h : ¬ 100 * l < 20 * e) :
    art24_genderOk n w e l = true ↔ Law.Profissoes.Ordens.genderOk n w := by
  simp [art24_genderOk, Law.Profissoes.Ordens.genderOk, h, and_assoc]

/-- A 10-year inscription cliff for the bastonário. -/
theorem art24_bastonario_cliff (c : Candidate) (h1 : c.kind = .effective) (h2 : c.inscriptionInForce = true)
    (h3 : c.fullRights = true) (h4 : c.otherOfficesSameMandate = 0) (h5 : c.publicServiceManager = false)
    (h6 : c.manifestConflict = false) (h7 : c.otherFunctions = []) :
    art24_eligible c .bastonario .executive = decide (10 ≤ c.yearsInscribed) := by
  simp [art24_eligible, h1, h2, h3, h4, h5, h6, h7]

/-! ## Art. 26 — candidacies -/

/-- Source: Lei 159/2015 [anexo2] art. 26 n.ºs 1–4 (vigor 1900-01-01). A candidacy is admissible if filed with the
president of the AG mesa at least 60 days before the election, individualised per organ, signed by at least 50
(national organ) or 20 (regional organ) biologists with inscription in force, with the required contents. -/
def art26_admissible (filed election : Date) (national : Bool) (subscribers : Nat)
    (filedWithMesaPresident individualised contentsComplete : Bool) : Bool :=
  decide (filed.toDays + 60 ≤ election.toDays) && decide ((if national then 50 else 20) ≤ subscribers) &&
    filedWithMesaPresident && individualised && contentsComplete

/-! ## Art. 31 — resignation and suspension of mandate -/

inductive MandateRequest | resignation | suspension (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 31 (vigor 1900-01-01). On duly reasoned force majeure, the conselho nacional
may accept a resignation or a suspension of mandate for no more than six months. -/
def art31_grantable (forceMajeureReasoned : Bool) : MandateRequest → Bool
  | .resignation => forceMajeureReasoned
  | .suspension m => forceMajeureReasoned && decide (m ≤ 6)

/-! ## Arts. 37, 38, 39 — general assembly -/

inductive ConveningInitiative | mesa | conselhoDiretivo | conselhoNacional | conselhoFiscal
  | members (requesters : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 37 n.º 2 (vigor 1900-01-01). Extraordinary sessions are convened by the AG mesa
on its own initiative or at the request of the conselho diretivo, nacional or fiscal, or of at least 10 % of the
biologists with inscription in force and full rights (`eligible`). -/
def art37_validInitiative (eligible : Nat) : ConveningInitiative → Bool
  | .members k => decide (10 * k ≥ eligible)
  | _ => true

/-- Source: Lei 159/2015 [anexo2] art. 38 n.ºs 1–3 (vigor 1900-01-01). Convocation by the mesa president with at least
30 days' notice, with agenda, nature, place, date and time; for national elections the postal ballots go with it. -/
def art38_validConvocation (notice meeting : Date) (contentsComplete electoral ballotsSent : Bool) : Bool :=
  decide (notice.toDays + 30 ≤ meeting.toDays) && contentsComplete && (!electoral || ballotsSent)

/-- Source: Lei 159/2015 [anexo2] art. 39 n.ºs 1–3 (vigor 1900-01-01). A proxy is valid if given to a member with
inscription in force, by signed letter to the mesa with an ID copy naming the representative, and the representative
does not represent more than five absent members. -/
def art39_proxyValid (holderInscribed formalLetter : Bool) (alreadyRepresented : Nat) : Bool :=
  holderInscribed && formalLetter && decide (alreadyRepresented < 5)

/-- Source: Lei 159/2015 [anexo2] art. 39 n.º 3 (vigor 1900-01-01). Maximum number of absent members one present member
represents. -/
def art39_maxRepresented : Nat := 5

/-- Source: Lei 159/2015 [anexo2] art. 39 n.º 4 (vigor 1900-01-01). AG deliberations: absolute majority of the votes
validly cast. -/
def art39_approved (yes no : Nat) : Bool := decide (2 * yes > yes + no)

/-- With `p` members present, at most `6 p` votes can be cast. -/
theorem art39_vote_ceiling (p : Nat) (reps : List Nat) (hlen : reps.length = p)
    (h : ∀ r ∈ reps, r ≤ art39_maxRepresented) :
    p + Law.Profissoes.Ordens.sumL reps ≤ 6 * p := by
  subst hlen
  induction reps with
  | nil => simp [Law.Profissoes.Ordens.sumL]
  | cons x xs ih =>
    have hx := h x (by simp)
    have := ih (fun r hr => h r (by simp [hr]))
    simp only [Law.Profissoes.Ordens.sumL, List.length_cons, art39_maxRepresented] at *
    omega

/-! ## Arts. 46-B, 46-D — conselho de supervisão -/

/-- Source: Lei 159/2015 [anexo2] art. 46-B n.ºs 1–2 (vigor 1900-01-01). Five voting members: two professionals
inscribed, two from higher education not inscribed, one co-opted non-inscribed personality; the provedor sits ex
officio without vote. -/
structure SupervisionCouncil where
  profession : Nat
  academia : Nat
  coopted : Nat
  provedorNonVoting : Bool

def art46B_valid (s : SupervisionCouncil) : Bool :=
  s.profession == 2 && s.academia == 2 && s.coopted == 1 && s.provedorNonVoting

/-- Source: Lei 159/2015 [anexo2] art. 46-B n.º 1 c) (vigor 1900-01-01). The co-opted member is chosen by absolute
majority of the four members of a) and b). -/
def art46B_coopted (votesFor : Nat) : Bool := decide (2 * votesFor > 4)

/-- Source: Lei 159/2015 [anexo2] art. 46-D (vigor 1900-01-01). Deliberations by majority of the votes cast. -/
def art46D_approved (yes cast : Nat) : Bool := decide (2 * yes > cast)

/-- The 2/2/1 split satisfies the Lei 2/2013 40/40/20 frame; neither the two professionals nor the two academics can
co-opt alone. -/
theorem art46B_split_and_cooptation :
    Law.Profissoes.Ordens.splitOk 5 2 2 1 ∧ art46B_coopted 2 = false ∧ art46B_coopted 3 = true := by
  unfold Law.Profissoes.Ordens.splitOk; decide

/-! ## Arts. 59, 60 — internal referendum -/

/-- Source: Lei 159/2015 [anexo2] art. 59 n.ºs 3–4 (vigor 1900-01-01). An amendment to referendum questions is
admissible if written, sent to the conselho diretivo during the debate period by identified members, and the
proposal was not subscribed by at least 3 % of the effective members in full rights. -/
def art59_amendmentAdmissible (subscribers effectiveMembers : Nat) (written inDebatePeriod identified : Bool) : Bool :=
  !decide (100 * subscribers ≥ 3 * effectiveMembers) && written && inDebatePeriod && identified

/-- Source: Lei 159/2015 [anexo2] art. 60 n.º 1 (vigor 2024-03-01). Binding if voters exceed half the effective members
on the rolls, or the proposal gets more than 66 % with participation above 40 %. -/
def art60_binding (members voters yes : Nat) : Bool :=
  decide (2 * voters > members) || (decide (100 * yes > 66 * voters) && decide (100 * voters > 40 * members))

theorem art60_eq_ordens (m v y : Nat) : art60_binding m v y = true ↔ Law.Profissoes.Ordens.binding m v y := by
  simp [art60_binding, Law.Profissoes.Ordens.binding]

/-- Source: Lei 159/2015 [anexo2] art. 60 n.º 2 (vigor 2024-03-01). Dissolution proposals need the express vote of two
thirds of the members on the rolls. -/
def art60_dissolutionApproved (members yes : Nat) : Bool := decide (3 * yes ≥ 2 * members)

/-- A dissolution vote meeting n.º 2 is automatically binding under n.º 1 (for a non-empty roll). -/
theorem art60_dissolution_binding (m v y : Nat) (hm : 0 < m) (hy : y ≤ v)
    (h : art60_dissolutionApproved m y = true) : art60_binding m v y = true := by
  simp [art60_dissolutionApproved, art60_binding] at *; omega

/-! ## Art. 65 — organisations of other Member States -/

/-- Source: Lei 159/2015 [anexo2] art. 65 n.ºs 1–2 (vigor 2024-03-01). A permanent representation of an EU/EEA
organisation of professionals equated to biologists is equated to a sociedade de biólogos if its manager is a
professional and the voting capital belongs mostly to professionals and/or qualifying organisations; without share
capital, the majority of voting rights must belong to the professionals. -/
def art65_equated (euEeaPermanentRep managerIsProfessional hasCapital : Bool)
    (profCapital qualifyingOrgCapital totalVotingCapital profVotes totalVotes : Nat) : Bool :=
  euEeaPermanentRep && managerIsProfessional &&
    (if hasCapital then decide (2 * (profCapital + qualifyingOrgCapital) > totalVotingCapital)
     else decide (2 * profVotes > totalVotes))

/-! ## Art. 70 — suspension for a criminal prejudicial question -/

/-- Source: Lei 159/2015 [anexo2] art. 70 n.º 2 (vigor 1900-01-01). Disciplinary proceedings may be suspended, for at
most one year, when criminal proceedings on the same facts exist and a question cannot be decided in them. -/
def art70_suspensionOk (criminalSameFacts prejudicialQuestion : Bool) (suspendedOn suspendedUntil : Date) : Bool :=
  criminalSameFacts && prejudicialQuestion && decide (suspendedUntil ≤ addYears suspendedOn 1)

/-- Source: Lei 159/2015 [anexo2] art. 70 n.º 4 (vigor 1900-01-01). Once the period has run without the question being
resolved, it is decided in the disciplinary proceedings (period from n.º 2; see the header note). -/
def art70_decideInDisciplinary (suspendedUntil today : Date) (resolved : Bool) : Bool :=
  !resolved && decide (suspendedUntil < today)

/-! ## Art. 73 — prescription of disciplinary proceedings -/

inductive InfractionType | instantaneous | continued | permanent
  deriving DecidableEq, Repr

structure Infraction where
  type : InfractionType
  practice : Date
  lastAct : Date
  cessation : Date
  /-- prescription period (years) of the crime, if the facts are also a crime -/
  criminalYears : Option Nat

/-- Source: Lei 159/2015 [anexo2] art. 73 n.ºs 3–4 (vigor 1900-01-01). Start of the period: practice, last act, or end
of consummation. -/
def art73_start (i : Infraction) : Date :=
  match i.type with
  | .instantaneous => i.practice
  | .continued => i.lastAct
  | .permanent => i.cessation

/-- Source: Lei 159/2015 [anexo2] art. 73 n.ºs 1–2 (vigor 1900-01-01). Three years, or the longer criminal period. -/
def art73_years (i : Infraction) : Nat :=
  match i.criminalYears with
  | some p => max 3 p
  | none => 3

/-- Source: Lei 159/2015 [anexo2] art. 73 n.ºs 6 b), 7 (vigor 1900-01-01). Days of b) suspension counted (impossibility
of notifying the final decision for a reason imputable to the accused), capped at two years from its start. -/
def art73_bSuspensionDays (from_ to_ : Date) : Nat :=
  (if to_ ≤ addYears from_ 2 then to_ else addYears from_ 2).toDays - from_.toDays

/-- Source: Lei 159/2015 [anexo2] art. 73 n.ºs 1–4, 6, 8–10 (vigor 1900-01-01). The proceedings prescribe on `today`
if the period, running from the start or the last interruption (notification of instauration or of the accusation),
plus the suspension accrued since, has elapsed.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def art73PrescribedN1 (i : Infraction) (interruptions : List Date) (suspDays : Nat)
    (today : Date) : Bool :=
  let s := interruptions.foldl (fun a d => if a < d then d else a) (art73_start i)
  decide (((addYears s (art73_years i)).addDays suspDays) < today)

/-- Source: Lei 159/2015 [anexo2] art. 73 n.º 5 (vigor 1900-01-01). They also prescribe if no disciplinary process is
started within one year of knowledge / participation. -/
def art73_prescribedN5 (knowledge : Date) (instituted : Option Date) (today : Date) : Bool :=
  let limit := addYears knowledge 1
  let late := match instituted with
    | some d => decide (limit < d)
    | none => true
  late && decide (limit < today)

def art73Extinct (i : Infraction) (interruptions : List Date) (suspDays : Nat) (knowledge : Date)
    (instituted : Option Date) (today : Date) : Bool :=
  art73PrescribedN1 i interruptions suspDays today || art73_prescribedN5 knowledge instituted today

/-- The criminal period only ever lengthens the three years. -/
theorem art73_years_ge_three (i : Infraction) : 3 ≤ art73_years i := by
  unfold art73_years; split <;> omega

/-- The b) suspension never counts for more than two years. -/
theorem art73_b_cap_example :
    art73_bSuspensionDays ⟨2020, 1, 1⟩ ⟨2025, 1, 1⟩ = art73_bSuspensionDays ⟨2020, 1, 1⟩ ⟨2022, 1, 1⟩ := by decide

/-- Three-year cliff for an instantaneous infraction, and the effect of an interruption. -/
theorem art73_example :
    let i : Infraction := ⟨.instantaneous, ⟨2020, 1, 10⟩, ⟨2020, 1, 10⟩, ⟨2020, 1, 10⟩, none⟩
    art73PrescribedN1 i [] 0 ⟨2023, 1, 10⟩ = false ∧
    art73PrescribedN1 i [] 0 ⟨2023, 1, 11⟩ = true ∧
    art73PrescribedN1 i [⟨2022, 6, 1⟩] 0 ⟨2023, 1, 11⟩ = false := by decide

/-! ## Art. 76 — instauration -/

inductive Accused | bastonario | deontologicalMember | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 76 n.º 3 (vigor 2024-03-01). Proceedings against the bastonário or a serving
member of the conselho deontológico require an AG deliberation by absolute majority; otherwise the competent organ
decides. -/
def art76_mayInstitute (a : Accused) (competentOrganDecides : Bool) (agYes agNo : Nat) : Bool :=
  match a with
  | .ordinary => competentOrganDecides
  | _ => art39_approved agYes agNo

/-! ## Art. 79 — sanctions -/

inductive Sanction | advertencia | repreensaoRegistada | suspC (months : Nat) | suspD (months : Nat)
  | suspE (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 79 n.º 1 (vigor 2024-03-01). c) up to 6 months; d) 6 months to 2 years;
e) 2 to 10 years. -/
def Sanction.valid : Sanction → Bool
  | .suspC m => decide (1 ≤ m ∧ m ≤ 6)
  | .suspD m => decide (6 ≤ m ∧ m ≤ 24)
  | .suspE m => decide (24 ≤ m ∧ m ≤ 120)
  | _ => true

def Sanction.rank : Sanction → Nat
  | .advertencia => 0
  | .repreensaoRegistada => 1
  | .suspC _ => 2
  | .suspD _ => 3
  | .suspE _ => 4

theorem art79_ranges_overlap :
    (Sanction.suspC 6).valid ∧ (Sanction.suspD 6).valid ∧ (Sanction.suspD 24).valid ∧ (Sanction.suspE 24).valid := by
  decide

structure Conduct where
  lightFault : Bool
  culpaExceedsWarning : Bool
  grossNegligenceOrDisinterest : Bool
  seriousAffectingDignity : Bool
  crimeOverTwoYears : Bool
  reincidenceOfSerious : Bool

/-- Source: Lei 159/2015 [anexo2] art. 79 n.ºs 2–6 (vigor 2024-03-01). Grounds for each sanction. -/
def art79_applicable (c : Conduct) (s : Sanction) : Bool :=
  s.valid && match s with
  | .advertencia => c.lightFault
  | .repreensaoRegistada => c.lightFault && c.culpaExceedsWarning
  | .suspC _ => c.grossNegligenceOrDisinterest
  | .suspD _ => c.seriousAffectingDignity
  | .suspE _ => c.crimeOverTwoYears || c.reincidenceOfSerious

/-- Source: Lei 159/2015 [anexo2] art. 79 n.º 7 (vigor 2024-03-01). A sanction more serious than repreensão registada
removes an office holder from office at once. -/
def art79_removedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool := holdsOffice && decide (1 < s.rank)

/-- How a sanction is executed. -/
inductive Measure | advertencia | repreensao | suspension (months : Nat) | tempInterdiction (months : Nat)
  | defInterdiction
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 79 n.º 8 (vigor 2024-03-01). For professionals in free provision of services the
sanctions of n.ºs 4–6 take the form of temporary or definitive interdiction ("consoante os casos": `definitive`). -/
def art79_measure (freeProvision definitive : Bool) : Sanction → Measure
  | .advertencia => .advertencia
  | .repreensaoRegistada => .repreensao
  | .suspC m | .suspD m | .suspE m =>
    if freeProvision then (if definitive then .defInterdiction else .tempInterdiction m) else .suspension m

/-! ## Art. 84 — public hearing and qualified majority -/

/-- Source: Lei 159/2015 [anexo2] art. 84 n.ºs 1–2 (vigor 1900-01-01). Suspensions over two years need a public hearing
and two thirds of the members of the competent organ. -/
def art84_guarded : Measure → Bool
  | .suspension m => decide (24 < m)
  | _ => false

def art84_mayApply (m : Measure) (publicHearing : Bool) (yes organMembers : Nat) : Bool :=
  !art84_guarded m || (publicHearing && decide (3 * yes ≥ 2 * organMembers))

/-- With the interdiction taken as a sanction apart from the suspension, the conduct of art. 79
n.º 6 at 10 years needs the public hearing and the 2/3 for a member, but not for a free-provision
professional. If the interdiction is the form the suspension takes, art. 84 covers both. -/
theorem art84_free_provision_not_guarded_if_separate_sanction (n : Nat) :
    art84_mayApply (art79_measure false false (.suspE 120)) false 0 n = false ∧
    art84_mayApply (art79_measure true true (.suspE 120)) false 0 n = true ∧
    art84_mayApply (art79_measure true false (.suspE 120)) false 0 n = true := by
  simp [art84_mayApply, art79_measure, art84_guarded]

/-! ## Art. 80 — graduation -/

structure GradingFacts where
  yearsPracticeWithoutSanction : Nat
  spontaneousConfession : Bool
  cooperation : Bool
  damagesRepaired : Bool
  premeditation : Bool
  collusion : Bool
  /-- date on which a previous conviction became final, if any -/
  priorFinal : Option Date
  infractionDate : Date
  accumulation : Bool
  duringSanction : Bool
  damageCents : Cents
  /-- alçada dos tribunais da relação (parameter) -/
  alcadaRelacao : Cents

inductive Mitigating | longPractice | confession | cooperation | repair
  deriving DecidableEq, Repr

inductive Aggravating | premeditation | collusion | reincidence | accumulation | duringSanction | largeDamage
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 80 n.º 3 c) (vigor 1900-01-01). Reincidence: infraction within five years of the
day a previous conviction became final. -/
def art80_reincidence (priorFinal : Option Date) (infraction : Date) : Bool :=
  match priorFinal with
  | some d => decide (d ≤ infraction) && decide (infraction < addYears d 5)
  | none => false

/-- Source: Lei 159/2015 [anexo2] art. 80 n.º 2 (vigor 1900-01-01). Mitigating circumstances. -/
def art80_mitigating (g : GradingFacts) : List Mitigating :=
  (if 5 < g.yearsPracticeWithoutSanction then [.longPractice] else []) ++
  (if g.spontaneousConfession then [.confession] else []) ++
  (if g.cooperation then [.cooperation] else []) ++
  (if g.damagesRepaired then [.repair] else [])

/-- Source: Lei 159/2015 [anexo2] art. 80 n.º 3 (vigor 1900-01-01). Aggravating circumstances; f) damage above half the
alçada of the courts of appeal. -/
def art80_aggravating (g : GradingFacts) : List Aggravating :=
  (if g.premeditation then [.premeditation] else []) ++
  (if g.collusion then [.collusion] else []) ++
  (if art80_reincidence g.priorFinal g.infractionDate then [.reincidence] else []) ++
  (if g.accumulation then [.accumulation] else []) ++
  (if g.duringSanction then [.duringSanction] else []) ++
  (if 2 * g.damageCents > g.alcadaRelacao then [.largeDamage] else [])

/-- "seguidos ou interpolados": six sanction-free years in total and a recent final conviction coexist. -/
theorem art80_mitigating_and_reincidence :
    let g : GradingFacts := ⟨6, false, false, false, false, false, some ⟨2023, 1, 1⟩, ⟨2024, 1, 1⟩, false, false,
      0, 3000000⟩
    Mitigating.longPractice ∈ art80_mitigating g ∧ Aggravating.reincidence ∈ art80_aggravating g := by decide

/-! ## Art. 81 — accessory sanctions -/

inductive Accessory | training | restitution | feeLoss | benefitLoss | ineligibility (years : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 81 n.ºs 1–2 (vigor 1900-01-01). Accessory sanctions go with a disciplinary
sanction, may be cumulated, and ineligibility lasts at most six years. -/
def art81_valid (withMainSanction : Bool) (acc : List Accessory) : Bool :=
  withMainSanction && acc.all fun a => match a with
    | .ineligibility y => decide (y ≤ 6)
    | _ => true

/-! ## Art. 83 — suspension of sanctions -/

inductive Art83Reading | refAlineaD | anySuspensionUnderTwoYears
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 83 n.º 1 (vigor 1900-01-01). Sanctions "inferiores à suspensão do exercício da
atividade profissional até dois anos" may be suspended for one to three years, on the stated judgment. -/
def art83_suspendable (r : Art83Reading) (judgment : Bool) (s : Sanction) (years : Nat) : Bool :=
  let inferior := match r, s with
    | _, .advertencia | _, .repreensaoRegistada => true
    | _, .suspC _ => true
    | .refAlineaD, .suspD _ => false
    | .anySuspensionUnderTwoYears, .suspD m => decide (m < 24)
    | _, .suspE _ => false
  judgment && inferior && decide (1 ≤ years ∧ years ≤ 3)

/-- Source: Lei 159/2015 [anexo2] art. 83 n.º 2 (vigor 1900-01-01). The suspension ends on a final conviction in new
disciplinary proceedings. -/
def art83_suspensionContinues (newFinalConviction : Bool) : Bool := !newFinalConviction

theorem art83_readings_differ (m : Nat) :
    art83_suspendable .refAlineaD true (.suspD m) 1 = false ∧
    art83_suspendable .anySuspensionUnderTwoYears true (.suspD m) 1 = decide (m < 24) := by
  simp [art83_suspendable]

end Law.Acts.Lei_159_2015.P014
