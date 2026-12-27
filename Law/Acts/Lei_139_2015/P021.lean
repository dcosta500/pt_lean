import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 139/2015 [anexo] (Estatuto da Ordem dos Contabilistas Certificados), arts. 54-116 (batch 021)

## Articles formalized
* 54 (conselho diretivo): the two dated duties, plan and budget for year `y` by 30 November of `y - 1` (a)
  and the yearly report to the Assembleia da República and the Government by 31 March (r).
* 54-A (conselho de supervisão): 2 inscribed + 2 non-inscribed academics + 1 co-opted non-inscribed voting
  members; co-optation by absolute majority of the four; provedor without vote; president among the
  non-inscribed; two substitutes (one inscribed, one not). `sup_matches_lapp_split`: the 2/2/1 split is the
  40/40/20 split of Lei 2/2013 art. 15-A n.º 3 (read in this session).
* 54-B b): the A3ES binding opinion is due within 120 days of the request.
* 64 (candidacies): seniority conditions (10 / 5 years, n.º 3), list deadline 60 days before the election
  (n.º 4), subscribers 5 % of the círculo capped at 100 (n.º 5), gender rule 40 % with the 20 % exception (n.º 7).
* 65 (dates): last quarter of the year the mandate ends; interim election within three months; only singular
  members in full exercise of their rights vote.
* 67 n.º 4, 68 (referendum): 3 % proposals cannot be amended save contrary opinion of the supervisory council;
  binding force.
* 72 (duties towards clients): grounds lifting professional secrecy (n.º 1 d)); the duty to sign in the last
  three months of the exercise (n.º 2).
* 75 d): 30 days to report a change of professional domicile.
* 85 (prescription of the disciplinary procedure), 86-88 (sanctions, fine caps, accessory sanctions), 89
  (which sanction for which infraction), 92-93 (attenuating / aggravating circumstances, reincidence,
  cumulation), 94 (prescription of sanctions), 95 (fines payable in 30 days), 102 (preventive suspension),
  103-104 (defence, witnesses, written pleadings), 105 n.ºs 2-3 (two-thirds majority, who may appeal),
  114 (rehabilitation), 116 n.º 2 (51 % rule for professional companies).

## Modelling choices and readings
* Judgment facts (culpa, "boa conduta", "motivo justificado", "graves prejuízos", …) are `Bool` inputs. Multi-year
  periods are in whole months (ℕ) counted from the trigger; day periods (20, 30, 60, 90, 120 days) in days (ℕ);
  dated duties use `Law.Date`. "nos três meses seguintes" is inclusive.
* art. 92 c) «por mais de cinco anos» is five years and one day, so that input has the whole months
  and the days beyond them. The text does not say whether interrupted periods add up: the input is
  the period the caller counts.
* `plusMonths` keeps the day of the month; when that day does not exist (30 Nov + 3 months = "30 Feb") the
  lexicographic order on `Date` makes it behave as the end of the target month.
* 64 n.º 5: "5 % dos contabilistas certificados inscritos no círculo" is read as rounded up.
* 85 n.º 3 (criminal periods above three years) is applied to the procedure period of n.º 2, which it expressly
  qualifies ("salvo o disposto no número seguinte"). The interruptions of n.º 7 (notification of the institution
  and of the accusation) restart the period; `proc_bound` bounds the total when each interruption comes in time.
* 89 n.º 3 ("sanção não superior a multa") is encoded as the set {advertência, multa}; the other grounds name one
  sanction.
* 72 n.º 2 "quando faltarem menos de três meses para o fim do exercício" is read as: the end of the exercise is
  less than three months away *or already past* (declarations and accounts are signed after the year ends).

## FINDINGS
* `academic_seat_unfillable`: depends on the reading. Art. 64 n.º 3 b) allows only «os membros com
  cinco anos de inscrição e exercício efetivo da profissão» to stand for «membro do conselho de
  supervisão», while art. 54-A n.º 1 b) requires two of those members to be «não inscritos na
  associação profissional» and n.º 2 has them elected.
  - The condition of art. 64 n.º 3 b) covers every seat of the council. If "membros" means members
    of the Ordem, no person can validly stand for the academic seats; if past inscription years
    count, only former accountants with five years' practice can.
  - It covers only the seats of the inscribed members. The election «deve garantir a eleição de
    membros inscritos e membros não inscritos nos termos do n.º 1» (art. 54-A n.º 3), and Lei 2/2013
    art. 15-A n.º 3 b), which requires the non-inscribed academics, prevails over the statute
    (art. 52 n.º 1). No defect. No theorem encodes this reading.

## Notes (not findings)
* `arrears_conflict`, `arrears_overlap_exists`: art. 89 n.º 3 (non-payment of the charges of art. 75
  c) for more than 180 days, not cured after notification: "sanção não superior a multa") and n.º 4
  f) (culpable non-payment of quotas for more than 12 months: suspensão) can both cover the same
  arrears, with different sanctions. This is not a conflict: n.º 4 f) is the exception to the rule
  of n.º 3. Lei 2/2013 art. 18 n.º 3 bars suspension for non-payment of quotas and n.º 4 excepts it
  "quando se apure que aquele incumprimento é culposo e se prolongue por um período superior a 12
  meses".
* 89 n.º 4 b) excepts the cases "admitidos pela alínea c) do n.º 1 do artigo 72.º"; the dispensation of secrecy is
  in alínea d). A disclosure dispensed under d) is not a breach anyway, so the rule is unchanged.
* 89 n.º 4 f) says "em prejuízo do disposto no n.º 5 do artigo 18.º da Lei n.º 2/2013" — evidently "sem
  prejuízo"; that n.º 5 (read in this session) bars suspension once the quotas are voluntarily paid.
* 68 counts "membros efetivos inscritos nos cadernos eleitorais" where Lei 2/2013 art. 21 n.º 5 (read) counts the
  "membros da associação": the rules coincide on the same base (`binding_eq_lapp`), but a roll smaller than the
  membership makes 68 easier to satisfy (`roll_base_laxer`).
* 86 n.º 3 and 88 n.º 1 b) both allow restitution of sums, documents or fees cumulatively (redundant).
* 102 n.º 2: preventive suspension is credited only against a suspension sanction; nothing is credited if the
  final sanction is advertência or multa (`preventive_credit_only_suspension`).
* 105 n.º 3 names the AT and the participant as appellants besides the accused; Lei 2/2013 art. 18 n.º 9 (read)
  gives standing to further persons; 105 n.º 3 does not say "only", so no conflict is claimed.
* Cross-order (Lei 140/2015 arts. 93, 106, read): CC fines never carry the inhibition of 88 a) while OROC fines
  may carry 5 years (`cc_vs_oroc_inhibition`); CC sanction prescription equals OROC's where OROC has one and also
  covers plain advertência (`cc_vs_oroc_prescription`).

## Left out
* Pure competences of 54 b)-q), 54-B a), c)-j), 67 n.ºs 1-3, 72 n.º 1 a)-c), e)-f), 75 a)-c), e)-g), 86 n.º 2
  and 105 n.º 1 (no decidable condition beyond who acts); 87 n.ºs 1, 3, 4 (descriptions of the sanctions).
-/

namespace Law.Acts.Lei_139_2015.P021

open Law

/-- Same day `k` months later (see the header on non-existent days). -/
def plusMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  ⟨t.y + mm / 12, mm % 12 + 1, t.d⟩

/-! ## Art. 54 — dated duties of the conselho diretivo -/

/-- Source: Lei 139/2015 [anexo] art. 54 a) (vigor 2024-03-01). The plan of activities and the budget for
calendar year `y` must be prepared by 30 November of year `y - 1`. -/
def planOnTime (y : Nat) (done : Date) : Bool := decide (done ≤ ⟨y - 1, 11, 30⟩)

/-- Source: Lei 139/2015 [anexo] art. 54 r) (vigor 2024-03-01). The yearly report on the exercise of the
Ordem's attributions to the Assembleia da República and the Government, due by 31 March of each year. -/
def aprReportOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y, 3, 31⟩)

/-! ## Art. 54-A — conselho de supervisão -/

/-- Seats of the supervisory council. -/
inductive SupSeat
  | professional | academic | coopted | provedor
  deriving DecidableEq, Repr

/-- Source: Lei 139/2015 [anexo] art. 54-A n.º 1 (vigor 2024-03-01). Voting seats per category: a) 2
inscribed professionals, b) 2 non-inscribed academics, c) 1 co-opted non-inscribed personality; n.º 4: the
provedor sits ex officio without vote. -/
def SupSeat.voting : SupSeat → Nat
  | .professional => 2 | .academic => 2 | .coopted => 1 | .provedor => 0

/-- Source: Lei 139/2015 [anexo] art. 54-A n.º 1 (vigor 2024-03-01). Whether the holder must be inscribed
in the Ordem (`none`: the statute does not say, for the provedor). -/
def SupSeat.inscribed : SupSeat → Option Bool
  | .professional => some true | .academic => some false | .coopted => some false | .provedor => none

/-- Source: Lei 139/2015 [anexo] art. 54-A n.º 2 (vigor 2024-03-01). Seats a) and b) are elected by the
inscribed members (proportional representation). -/
def SupSeat.elected : SupSeat → Bool
  | .professional => true | .academic => true | _ => false

def supVotingTotal : Nat :=
  SupSeat.professional.voting + SupSeat.academic.voting + SupSeat.coopted.voting

/-- The 2/2/1 composition is exactly the 40/40/20 split of Lei 2/2013 art. 15-A n.º 3, with an odd total. -/
theorem sup_matches_lapp_split :
    Law.Profissoes.Ordens.splitOk supVotingTotal SupSeat.professional.voting SupSeat.academic.voting
      SupSeat.coopted.voting ∧ supVotingTotal % 2 = 1 := by
  unfold Law.Profissoes.Ordens.splitOk; decide

/-- Source: Lei 139/2015 [anexo] art. 54-A n.º 1 c) (vigor 2024-03-01). Co-optation by absolute majority
of the four members of a) and b). -/
def cooptOk (yes : Nat) : Prop := 2 * yes > 4

theorem coopt_needs_three (yes : Nat) : cooptOk yes ↔ 3 ≤ yes := by unfold cooptOk; omega

/-- Source: Lei 139/2015 [anexo] art. 54-A n.º 5 (vigor 2024-03-01). The president is elected by the
members from among those not inscribed in the Ordem. -/
def presidentEligible (s : SupSeat) : Bool := s.inscribed == some false

/-- Source: Lei 139/2015 [anexo] art. 54-A n.º 6 (vigor 2024-03-01). Two substitutes, one inscribed and one
not (`inscribedFlags` lists the inscription status of each substitute). -/
def substitutesOk (inscribedFlags : List Bool) : Prop :=
  inscribedFlags.length = 2 ∧ true ∈ inscribedFlags ∧ false ∈ inscribedFlags

/-! ## Art. 54-B b) — A3ES opinion -/

/-- Source: Lei 139/2015 [anexo] art. 54-B b) (vigor 2024-03-01). The binding opinion of the Agência de
Avaliação e Acreditação do Ensino Superior is issued within 120 days of the request (days from the request). -/
def a3esOpinionOnTime (requestDay opinionDay : Nat) : Prop :=
  requestDay ≤ opinionDay ∧ opinionDay ≤ requestDay + 120

/-! ## Art. 64 — candidacies -/

/-- Offices with a seniority condition (n.º 3), plus the others. -/
inductive Office
  | bastonario | presJurisdicional | presFiscal | diretivo | supervisao | jurisdicional | other
  deriving DecidableEq, Repr

/-- Source: Lei 139/2015 [anexo] art. 64 n.º 3 (vigor 2024-03-01). Minimum years of inscription and effective
practice: a) bastonário and president of the conselho jurisdicional 10; b) president of the conselho fiscal,
members of the conselho diretivo, of the conselho de supervisão and of the conselho jurisdicional 5. -/
def minYears : Office → Nat
  | .bastonario => 10 | .presJurisdicional => 10
  | .presFiscal => 5 | .diretivo => 5 | .supervisao => 5 | .jurisdicional => 5
  | .other => 0

/-- A would-be candidate: whether currently inscribed (a member of the Ordem) and the years of inscription
with effective practice. -/
structure Candidate where
  inscribed : Bool
  years : Nat
  deriving Repr

/-- Source: Lei 139/2015 [anexo] art. 64 n.º 3 (vigor 2024-03-01). "Só podem candidatar-se": for the listed
offices the candidate must be a contabilista certificado / member of the Ordem with the minimum years. -/
def eligible (o : Office) (c : Candidate) : Prop :=
  0 < minYears o → c.inscribed = true ∧ minYears o ≤ c.years

/-- Art. 54-A n.º 1 b): an academic seat requires a person not inscribed in the Ordem. -/
def academicSeatOk (c : Candidate) : Prop := c.inscribed = false

/-- Finding that depends on the reading: if art. 64 n.º 3 b) covers every seat of the supervisory
council, no person qualifying for an academic seat (54-A n.º 1 b), elected under n.º 2) can validly
stand. If it covers only the seats of the inscribed members (54-A n.º 3), there is no defect. -/
theorem academic_seat_unfillable (c : Candidate) (h : academicSeatOk c) : ¬ eligible .supervisao c := by
  unfold academicSeatOk at h; unfold eligible; simp [minYears, h]

/-- Even on the weakest reading (only past years count, membership not required), the academic seats are
open only to persons with five years of past inscription and practice. -/
def eligibleWeak (o : Office) (c : Candidate) : Prop := minYears o ≤ c.years

theorem academic_seat_weak_reading (c : Candidate) (h : eligibleWeak .supervisao c) : 5 ≤ c.years := h

/-- Source: Lei 139/2015 [anexo] art. 64 n.º 4 (vigor 2024-03-01). The period for lists ends 60 days before
the date of the election. -/
def listOnTime (submitted election : Date) : Prop := submitted.toDays + 60 ≤ election.toDays

/-- Source: Lei 139/2015 [anexo] art. 64 n.º 5 (vigor 2024-03-01). Subscribers required: 5 % of the
accountants inscribed in the círculo (rounded up), at most 100. -/
def requiredSubscribers (inscribed : Nat) : Nat := min ((5 * inscribed + 99) / 100) 100

theorem subscribers_cap (n : Nat) : requiredSubscribers n ≤ 100 := by
  unfold requiredSubscribers; omega

/-- The cap of 100 binds from 1 981 inscribed accountants in the círculo. -/
theorem subscribers_cap_binds (n : Nat) : requiredSubscribers n = 100 ↔ 1981 ≤ n := by
  unfold requiredSubscribers; omega

/-- Source: Lei 139/2015 [anexo] art. 64 n.º 7 (vigor 2024-03-01). A list of `n` names with `w` of one sex
complies if each sex is at least 40 % of the list, unless the less represented sex is below 20 % of the
electorate (`minority` of `electorate`). -/
def genderOk (n w minority electorate : Nat) : Prop :=
  100 * minority < 20 * electorate ∨ Law.Profissoes.Ordens.genderOk n w

/-- Outside the exception, a list of one or three names can never comply. -/
theorem gender_small_lists (n minority electorate : Nat) (hx : ¬ 100 * minority < 20 * electorate)
    (hn : n = 1 ∨ n = 3) : ∀ w, ¬ genderOk n w minority electorate := by
  intro w h
  rcases h with h | h
  · exact hx h
  · have := (Law.Profissoes.Ordens.gender_feasible_iff n).mp ⟨w, h⟩
    omega

/-! ## Art. 65 — dates -/

/-- Source: Lei 139/2015 [anexo] art. 65 n.º 1 (vigor 1900-01-01). Ordinary elections take place in the last
quarter of the year in which the mandate ends. -/
def electionDateOk (mandateEndYear : Nat) (d : Date) : Prop :=
  d.y = mandateEndYear ∧ 10 ≤ d.m ∧ d.m ≤ 12

/-- Source: Lei 139/2015 [anexo] art. 65 n.º 2 (vigor 1900-01-01). After lack of quorum or removal of an
organ, the interim election takes place within the three following months. -/
def interimOk (event d : Date) : Prop := event ≤ d ∧ d ≤ plusMonths event 3

/-- Source: Lei 139/2015 [anexo] art. 65 n.º 3 (vigor 1900-01-01). Only singular members in full exercise
of their rights vote. -/
def mayVote (singular fullRights : Bool) : Bool := singular && fullRights

/-- An election on 1 October (earliest ordinary date) closes the lists on 2 August. -/
theorem earliest_list_deadline : listOnTime ⟨2025, 8, 2⟩ ⟨2025, 10, 1⟩ ∧
    ¬ listOnTime ⟨2025, 8, 3⟩ ⟨2025, 10, 1⟩ := by
  unfold listOnTime; decide

/-! ## Arts. 67-68 — referendum -/

/-- Source: Lei 139/2015 [anexo] art. 67 n.º 4 (vigor 2024-03-01). A referendum proposal may be amended
unless it is subscribed by at least 3 % of the members in full enjoyment of their rights, in which case only a
contrary opinion of the conselho de supervisão allows it. -/
def amendable (subscribers members : Nat) (supervisionContrary : Bool) : Prop :=
  100 * subscribers < 3 * members ∨ supervisionContrary = true

/-- Source: Lei 139/2015 [anexo] art. 68 n.º 1 (vigor 2024-03-01). Binding if more than half of the
`roll` (members on the electoral rolls) take part, or if participation exceeds 40 % and the proposal obtains
more than 66 % of the votes (`v` voters, `y` yes). -/
def binding (roll v y : Nat) : Prop := 2 * v > roll ∨ (100 * v > 40 * roll ∧ 100 * y > 66 * v)

/-- On the same base, art. 68 is the rule of Lei 2/2013 art. 21 n.º 5. -/
theorem binding_eq_lapp (m v y : Nat) : binding m v y ↔ Law.Profissoes.Ordens.binding m v y := by
  unfold binding Law.Profissoes.Ordens.binding; omega

/-- A roll smaller than the membership makes art. 68 binding where the framework rule would not be. -/
theorem roll_base_laxer :
    binding 80 41 0 ∧ ¬ Law.Profissoes.Ordens.binding 100 41 0 := by
  unfold binding Law.Profissoes.Ordens.binding; omega

/-! ## Art. 72 — duties towards clients -/

/-- Source: Lei 139/2015 [anexo] art. 72 n.º 1 d) (vigor 1900-01-01). Professional secrecy can be lifted
only by the client entity, by a court decision or by the conselho diretivo. -/
def secrecyLifted (byClient byCourt byConselhoDiretivo : Bool) : Bool :=
  byClient || byCourt || byConselhoDiretivo

/-- Source: Lei 139/2015 [anexo] art. 72 n.º 2 (vigor 1900-01-01). Refusing to sign the tax returns and
financial statements is forbidden, save justified reason recognised by the Ordem, when less than three months
remain to the end of the exercise (`now` within three months of `exerciseEnd`, or later). -/
def refusalForbidden (now exerciseEnd : Date) (justifiedRecognised : Bool) : Prop :=
  justifiedRecognised = false ∧ exerciseEnd < plusMonths now 3

/-! ## Art. 75 d) — domicile -/

/-- Source: Lei 139/2015 [anexo] art. 75 d) (vigor 2024-03-01). Any change of professional domicile is
communicated to the Ordem within 30 days (days counted from the change). -/
def domicileNoticeOnTime (changeDay noticeDay : Nat) : Prop := noticeDay ≤ changeDay + 30

/-! ## Art. 85 — prescription of the disciplinary procedure (months) -/

/-- Source: Lei 139/2015 [anexo] art. 85 n.º 1 (vigor 2024-03-01). Instituting the procedure at month `i`
is timely iff fewer than three years have passed since the fact and it happens within three months of the
competent entity's knowledge `k`. -/
def institutionTimely (fact k i : Nat) : Prop := k ≤ i ∧ i < fact + 36 ∧ i ≤ k + 3

/-- Knowledge after the three years never allows a timely institution. -/
theorem late_knowledge_bars (fact k i : Nat) (hk : fact + 36 ≤ k) : ¬ institutionTimely fact k i := by
  unfold institutionTimely; omega

/-- Source: Lei 139/2015 [anexo] art. 85 n.ºs 2-3 (vigor 2024-03-01). The procedure prescribes in three
years, or in the criminal limitation period when the fact is also a crime and that period is longer. -/
def procPeriod (criminalPeriod : Option Nat) : Nat :=
  match criminalPeriod with
  | some p => if p > 36 then p else 36
  | none => 36

/-- Source: Lei 139/2015 [anexo] art. 85 n.ºs 4-8 (vigor 2024-03-01). Month at which the procedure
prescribes: a new period runs from the last interruption `lastInt` (notification of the institution or of the
accusation, n.ºs 7-8), extended by the suspensions of n.º 4 a) (`sa`, unbounded) and n.º 4 b) (`sb`, at most
two years, n.º 5). -/
def procDeadline (lastInt : Nat) (crim : Option Nat) (sa sb : Nat) : Nat :=
  lastInt + procPeriod crim + sa + min sb 24

/-- The suspension for impossible notification adds at most two years. -/
theorem notif_suspension_capped (l : Nat) (c : Option Nat) (sa sb : Nat) :
    procDeadline l c sa sb ≤ procDeadline l c sa 0 + 24 := by
  unfold procDeadline; omega

/-- Without suspensions or longer criminal periods, if the institution is notified (month `a`) before the
period from institution `i` runs out and the accusation (month `b`) before the new period runs out, the
procedure prescribes before `i + 108` months. -/
theorem proc_bound (i a b : Nat) (h1 : i ≤ a) (h2 : a < i + 36) (h3 : a ≤ b) (h4 : b < a + 36) :
    procDeadline b none 0 0 < i + 108 := by
  simp only [procDeadline, procPeriod]; omega

/-! ## Arts. 86-88 — sanctions -/

/-- Source: Lei 139/2015 [anexo] art. 86 n.º 1 (vigor 1900-01-01). Advertência, multa (cents), suspension up
to three years (months), expulsion. -/
inductive Sanction
  | adv | multa (c : Int) | susp (m : Nat) | expulsao
  deriving Repr

def Sanction.rank : Sanction → Nat
  | .adv => 0 | .multa _ => 1 | .susp _ => 2 | .expulsao => 3

/-- Source: Lei 139/2015 [anexo] art. 87 n.º 2 (vigor 2024-03-01). The fine does not exceed 10 × IAS
(singular persons) or 30 × IAS (legal persons), IAS in force at the date of the infraction; art. 86 n.º 1 c):
suspension up to three years. -/
def Sanction.valid (iasAtInfraction : Cents) (coletiva : Bool) : Sanction → Prop
  | .multa c => 0 < c ∧ c ≤ (if coletiva then 30 else 10) * iasAtInfraction
  | .susp m => 1 ≤ m ∧ m ≤ 36
  | _ => True

/-- Source: Lei 139/2015 [anexo] art. 86 n.º 2 (vigor 1900-01-01). Suspension and expulsion are
communicated by the conselho diretivo to the AT and to the clients. -/
def Sanction.communicated : Sanction → Bool
  | .susp _ => true | .expulsao => true | _ => false

/-- Source: Lei 139/2015 [anexo] art. 88 n.º 1 a) (vigor 2024-03-01). Maximum inhibition (months) from
office in the Ordem's organs: up to five years, only together with a suspension. -/
def inhibitionMax : Sanction → Nat
  | .susp _ => 60
  | _ => 0

/-- Contrast with OROC (Lei 140/2015 art. 93 n.º 2): a CC fine never carries inhibition while any CC
suspension may carry five years; an OROC fine may carry five years while a short OROC suspension carries
less. -/
theorem cc_vs_oroc_inhibition (c : Int) (m : Nat) (hm : m < 30) :
    inhibitionMax (.multa c) < inhibitionMax (.susp m) ∧
    Law.Profissoes.Ordens.orocInhibitionMax (.susp m) < Law.Profissoes.Ordens.orocInhibitionMax (.multa c) :=
  ⟨by simp [inhibitionMax], Law.Profissoes.Ordens.oroc_inhibition_nonmonotone c m hm⟩

/-! ## Art. 89 — which sanction for which infraction -/

/-- Grounds of art. 89 (n.º 4 a) is revoked). -/
inductive Ground
  | leve | negligencia | naoExercicioCargo | arrears
  | segredo | abandono | segredosComerciais | proveito | quotas | recusaAssinatura | angariacao
  | retencaoDocs | retencaoValores | art74 | zelo | regulamentos | formacao | qualidade | acessorias
  | gravesPrejuizos | dolo | inscricaoFalsa | condenacao | art70
  deriving DecidableEq, Repr

inductive Kind
  | adv | multa | susp | expulsao
  deriving DecidableEq, Repr

/-- Source: Lei 139/2015 [anexo] art. 89 (vigor 2024-03-01). Sanctions allowed for each ground: n.º 1
advertência (minor infractions); n.º 2 multa (negligence; not exercising an elected office); n.º 3 not above
multa (arrears of the charges of art. 75 c)); n.º 4 b)-p) suspension; n.º 5 a)-e) expulsion. -/
def allowed : Ground → Kind → Bool
  | .leve, k => k == .adv
  | .negligencia, k => k == .multa
  | .naoExercicioCargo, k => k == .multa
  | .arrears, k => k == .adv || k == .multa
  | .gravesPrejuizos, k => k == .expulsao
  | .dolo, k => k == .expulsao
  | .inscricaoFalsa, k => k == .expulsao
  | .condenacao, k => k == .expulsao
  | .art70, k => k == .expulsao
  | _, k => k == .susp

/-- Facts of a member's arrears. `start` is when the debt fell due, `now` the date of the decision. -/
structure Arrears where
  start : Date
  now : Date
  quotasUnpaid : Bool      -- the debt includes quotas (not only other charges)
  culpable : Bool
  notifiedNotCured : Bool  -- not paid within the period of the notification under art. 7 n.º 3

/-- Source: Lei 139/2015 [anexo] art. 89 n.º 3 (vigor 2024-03-01). Non-payment for more than 180 days, not
cured within the period of the express notification. -/
def n3Applies (a : Arrears) : Prop := a.start.toDays + 180 < a.now.toDays ∧ a.notifiedNotCured = true

/-- Source: Lei 139/2015 [anexo] art. 89 n.º 4 f) (vigor 2024-03-01). Culpable non-payment of quotas for
more than 12 months. -/
def n4fApplies (a : Arrears) : Prop :=
  a.quotasUnpaid = true ∧ a.culpable = true ∧ (⟨a.start.y + 1, a.start.m, a.start.d⟩ : Date) < a.now

/-- Not a conflict (see the notes in the header): taken without the exception of n.º 4 f), n.º 3 and
n.º 4 f) prescribe different sanctions whenever both apply. -/
theorem arrears_conflict (a : Arrears) (_h3 : n3Applies a) (_h4 : n4fApplies a) :
    ∀ k, ¬ (allowed .arrears k = true ∧ allowed .quotas k = true) := by
  intro k; cases k <;> decide

/-- …and the overlap is not empty: quotas due 1 Jan 2024, unpaid on 1 Mar 2025 after notification. -/
theorem arrears_overlap_exists :
    ∃ a : Arrears, n3Applies a ∧ n4fApplies a :=
  ⟨⟨⟨2024, 1, 1⟩, ⟨2025, 3, 1⟩, true, true, true⟩, by unfold n3Applies; decide,
    by unfold n4fApplies; decide⟩

/-! ## Arts. 92-93 — circumstances -/

/-- Source: Lei 139/2015 [anexo] art. 92 (vigor 1900-01-01). Number of special attenuating circumstances:
spontaneous confession, collaboration, more than five years of practice without any sanction.

`cleanDays`: days beyond the whole months. -/
def attenuating (confession collaboration : Bool) (cleanMonths cleanDays : Nat) : Nat :=
  (if confession then 1 else 0) + (if collaboration then 1 else 0) +
  (if 60 < cleanMonths ∨ (cleanMonths = 60 ∧ 0 < cleanDays) then 1 else 0)

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : attenuating false false 60 20 = 1 ∧ attenuating false false 60 0 = 0 := by decide

/-- Source: Lei 139/2015 [anexo] art. 93 n.º 3 (vigor 1900-01-01). Reincidence: the infraction is committed
before one year has elapsed from the day the previous sanction was fully served. -/
def reincidence (servedEnd t : Date) : Prop :=
  servedEnd < t ∧ t < (⟨servedEnd.y + 1, servedEnd.m, servedEnd.d⟩ : Date)

/-- Source: Lei 139/2015 [anexo] art. 93 n.º 4 (vigor 1900-01-01). Cumulation: two infractions on the same
occasion, or the second before the first was punished. -/
def cumulation (t1 t2 punished1 : Date) : Prop := t1 = t2 ∨ t2 < punished1

/-- Source: Lei 139/2015 [anexo] art. 93 n.º 1 d) (vigor 1900-01-01). Infraction committed while serving a
disciplinary sanction. -/
def duringSanction (servedStart servedEnd t : Date) : Prop := servedStart ≤ t ∧ t ≤ servedEnd

/-- Reincidence and "during the sanction" never overlap. -/
theorem reincidence_not_during (s e t : Date) (h : reincidence e t) : ¬ duringSanction s e t := by
  unfold reincidence at h; unfold duringSanction
  intro ⟨_, h2⟩
  have : e.key < t.key := h.1
  have : t.key ≤ e.key := h2
  omega

/-! ## Art. 94 — prescription of sanctions (months from the decision becoming final) -/

/-- Source: Lei 139/2015 [anexo] art. 94 (vigor 1900-01-01). Six months for advertência and multa, three
years for suspension, five years for expulsion. -/
def sanctionPrescription : Sanction → Nat
  | .adv => 6 | .multa _ => 6 | .susp _ => 36 | .expulsao => 60

theorem prescription_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    sanctionPrescription s ≤ sanctionPrescription t := by
  cases s <;> cases t <;> simp_all [Sanction.rank, sanctionPrescription]

/-- Map to the OROC ladder (Lei 140/2015 art. 93 n.º 1). -/
def toOroc : Sanction → Law.Profissoes.Ordens.OrocSanction
  | .adv => .adv | .multa c => .multa c | .susp m => .susp m | .expulsao => .expulsao

/-- CC prescription equals OROC's (Lei 140/2015 art. 106) wherever OROC has one; OROC has none for plain
advertência, which the CC statute covers. -/
theorem cc_vs_oroc_prescription (s : Sanction) :
    (Law.Profissoes.Ordens.orocSanctionPrescription (toOroc s) = none ∨
     Law.Profissoes.Ordens.orocSanctionPrescription (toOroc s) = some (sanctionPrescription s)) ∧
    Law.Profissoes.Ordens.orocSanctionPrescription (toOroc .adv) = none := by
  cases s <;> simp [toOroc, Law.Profissoes.Ordens.orocSanctionPrescription, sanctionPrescription]

/-! ## Art. 95 — fines -/

/-- Source: Lei 139/2015 [anexo] art. 95 n.º 2 (vigor 1900-01-01). Fines are paid within 30 days of the
notification of the decision (days). -/
def finePaidOnTime (notifDay payDay : Nat) : Prop := payDay ≤ notifDay + 30

/-! ## Art. 102 — preventive suspension -/

/-- Source: Lei 139/2015 [anexo] art. 102 n.º 1 b) (vigor 1900-01-01). Qualifying pronúncia: crime committed
in the profession, or punishable by imprisonment above three years (months) or a fine above 700 days. -/
def qualifyingCrime (inProfession : Bool) (maxPrisonMonths maxFineDays : Nat) : Bool :=
  inProfession || decide (maxPrisonMonths > 36) || decide (maxFineDays > 700)

/-- Source: Lei 139/2015 [anexo] art. 102 n.ºs 1-2 (vigor 1900-01-01). After the accusation, preventive
suspension for at most 90 days, if there is a risk of new infractions / disturbance of the inquiry, or the
accused was pronounced for a qualifying crime. -/
def preventiveOk (accused riskOrDisturbance pronounced : Bool) (days : Nat) : Prop :=
  accused = true ∧ (riskOrDisturbance = true ∨ pronounced = true) ∧ days ≤ 90

/-- Source: Lei 139/2015 [anexo] art. 102 n.º 2 (vigor 1900-01-01). Days of a suspension sanction still to
serve once the preventive suspension is deducted; other sanctions get no credit. -/
def daysToServe (sanctionSuspDays : Option Nat) (preventiveDays : Nat) : Nat :=
  match sanctionSuspDays with
  | some d => d - preventiveDays
  | none => 0

/-- Credit only against suspension: with a fine or advertência, the preventive days are lost. -/
theorem preventive_credit_only_suspension (p : Nat) (d : Nat) :
    daysToServe none p = 0 ∧ daysToServe (some d) p + p ≥ d := by
  simp [daysToServe]; omega

/-! ## Arts. 103-104 — defence -/

/-- Source: Lei 139/2015 [anexo] art. 103 n.º 1 (vigor 1900-01-01); art. 104 (vigor 1900-01-01). Defence
and written pleadings: 20 days each from notification. -/
def defenceOnTime (notifDay filedDay : Nat) : Prop := filedDay ≤ notifDay + 20

/-- Source: Lei 139/2015 [anexo] art. 103 n.º 5 (vigor 1900-01-01). At most five witnesses per fact and 20
in total (`perFact` lists the witnesses offered for each fact). -/
def witnessesOk (perFact : List Nat) : Prop :=
  (∀ x ∈ perFact, x ≤ 5) ∧ Law.Profissoes.Ordens.sumL perFact ≤ 20

/-- With up to four facts the total cap is idle; from five facts on it binds. -/
theorem witness_total_cap_idle (l : List Nat) (hl : l.length ≤ 4) (h : ∀ x ∈ l, x ≤ 5) :
    witnessesOk l := by
  refine ⟨h, ?_⟩
  have := Law.Profissoes.Ordens.sumL_le_len_mul l 5 h
  omega

theorem witness_total_cap_binds : ¬ witnessesOk [5, 5, 5, 5, 5] := by
  unfold witnessesOk Law.Profissoes.Ordens.sumL; decide

/-! ## Art. 105 — judgment -/

/-- Source: Lei 139/2015 [anexo] art. 105 n.º 2 (vigor 1900-01-01). Suspension above two years and expulsion
require two thirds of the votes of the members of the plenary / disciplinary section. -/
def needsTwoThirds : Sanction → Bool
  | .susp m => decide (m > 24)
  | .expulsao => true
  | _ => false

def twoThirdsOk (favour members : Nat) : Prop := 3 * favour ≥ 2 * members

/-- Cliff between 24 and 25 months of suspension. -/
theorem two_thirds_cliff : needsTwoThirds (.susp 24) = false ∧ needsTwoThirds (.susp 25) = true := by decide

inductive Party
  | arguido | at_ | participante | other
  deriving DecidableEq, Repr

/-- Source: Lei 139/2015 [anexo] art. 105 n.º 3 (vigor 1900-01-01). Besides the accused, the AT and the
entity that reported the infraction may appeal. -/
def mayAppeal : Party → Bool
  | .other => false
  | _ => true

/-! ## Art. 114 — rehabilitation -/

/-- Source: Lei 139/2015 [anexo] art. 114 n.º 1 (vigor 2024-03-01). After expulsion, rehabilitation may be
granted on a reasoned request if more than five years have passed since the decision became final and the
applicant has shown good conduct. -/
def rehabilitationOk (final request : Date) (goodConduct : Bool) : Prop :=
  plusMonths final 60 < request ∧ goodConduct = true

/-- Source: Lei 139/2015 [anexo] art. 114 n.º 2 (vigor 2024-03-01). After a refusal, a new request may be
filed three years from the refusal. -/
def newRequestOk (refusal request : Date) : Prop := plusMonths refusal 36 ≤ request

/-! ## Art. 116 — professional companies -/

/-- Source: Lei 139/2015 [anexo] art. 116 n.º 2 (vigor 1900-01-01). At least 51 % of the capital, of the
voting rights and of the members of the management bodies are certified accountants. -/
def companyOk (ccCapital capital ccVotes votes ccManagers managers : Nat) : Prop :=
  100 * ccCapital ≥ 51 * capital ∧ 100 * ccVotes ≥ 51 * votes ∧ 100 * ccManagers ≥ 51 * managers

/-- A two-person management needs both to be accountants; with three, two suffice. -/
theorem company_small_boards (k : Nat) :
    (100 * k ≥ 51 * 2 ↔ k ≥ 2) ∧ (100 * k ≥ 51 * 3 ↔ k ≥ 2) := by omega

end Law.Acts.Lei_139_2015.P021
