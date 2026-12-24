import Law.Common
import Law.Prazos.Counting

/-!
# Lei 28/1982 (Lei do Tribunal Constitucional) — batch 006

## Articles formalized
Context `corpo`: 15, 20, 26 (n.º 2-4), 31, 32, 62, 75-A, 77 (n.º 2, 4), 79, 79-A, 79-B, 79-D,
90, 91-C, 97, 103-A, 107, 111.

## Modelling choices and readings
* Time is a day index on a calendar `C` (holidays, férias judiciais, days with the court closed).
  `noPrazo start event last` is `start ≤ event ≤ last`: the day of the event is not counted and the
  last day counts. The last day depends on the kind of proceeding, because the act has no single
  rule:
  * Abstract review (art. 62). Art. 56 (vigor 1998-02-27) governs «Os prazos referidos nos artigos
    anteriores e nas secções seguintes», which are the sections of that subcapítulo: n.º 1, they
    «são contínuos»; n.º 2, an end on a day on which «o Tribunal esteja encerrado, incluindo aqueles
    em que for concedida tolerância de ponto, transfere-se [...] para o primeiro dia útil seguinte»;
    n.º 3, in secções III and IV they «suspendem-se, no entanto, durante as férias judiciais»;
    n.º 4, «acresce a dilação de 10 dias [...] quando os actos respeitem a órgão ou entidade
    sediados fora do continente da República». Art. 62 is in secção III (`fimFiscalizacao`). The
    dilação is an input for the author of the request; the acts of the registry and of the president
    do not have it. N.º 3 suspends every period of these proceedings, so also the 5 days of the
    registry; art. 43 n.º 7 («Na secretaria não há férias judiciais») is read as saying that the
    registry stays open, not that its periods run.
  * Appeals (arts. 75-A, 77, 79, 79-A, 79-B, 79-D). Art. 69 (vigor 1900-01-01) applies «as normas do
    Código de Processo Civil»: Lei 41/2013 [anexo] art. 138, continuous periods, suspended in the
    férias judiciais, with the same transfer. Art. 43 (vigor 2015-04-11) says when they run in the
    férias (`RegimeFerias`, `fimRecurso`).
  * Other proceedings (arts. 90, 91-C, 97, 103-A, 107, 111). By art. 43 n.º 2, «Relativamente aos
    restantes processos não há férias judiciais». The act does not say how their periods are
    counted; they are periods for procedural acts in court, so CPC art. 138 gives the rest:
    continuous, with the transfer (`fimOutroProcesso`).
  * Arts. 15 and 20 are not proceedings. The Código Civil applies (DL 47344/1966 [anexo] arts. 279
    and 296): consecutive days, and the 10 days to take office are transferred if they end on a
    Sunday or a holiday (`ccEnd`). The 2 days of art. 15 are counted backwards and not transferred.
* Art. 43 n.º 1 also applies the férias to the «respostas nos processos de apreciação da
  regularidade e da legalidade das contas de partidos políticos». Whether the appellant's reply of
  art. 103-A, in an appeal against a coima on those accounts, is one of them is not settled by the
  text, so `correEmFerias` is an input there.
* The periods given only as numbers of days (75-A n.º 5, 77 n.º 2, 79 to 79-B and 79-D) are days of
  the rule for appeals.
* Judgment facts are Bool inputs (e.g. "quando o considerar necessário", "se a julgar imprescindível").
* Art. 26 n.º 4: the maximum prison term is given in months, so that "superior a três anos" is strictly `> 36`.
* Art. 31/32: the "vencimento", the ministers' subsidy and the ministers' daily allowance are parameters. The percentage
  is applied exactly (`Law.scaled`, units 10⁻⁵ cent). Art. 32 n.º 2 "um terço" is returned in thirds (`* 3`) to stay exact.
  "mais dois dias por semana" is read as two extra paid days for every week of sessions (`weeks` input).
  Art. 31 n.º 3: the vice-president has the n.º 1 and n.º 2 rights with a 15 % subsidy.
* Art. 75-A n.º 4 (alínea i): "com as necessárias adaptações" is read as requiring only the n.º 1 elements; the
  adaptation of n.º 2/3 is not decidable from the text. If a judge invited and the applicant stayed silent, the text states no
  consequence (n.º 7 speaks only of the relator's invitation): `Outcome.noConsequenceStated`.
* Art. 103-A / 111: "resposta pelo recorrente no mesmo prazo" has two readings, concurrent with
  the Ministério Público's 10 days, or a fresh 10 days after its opinion; both are defined.
  By `reply_readings_differ`, for every vista they differ when the opinion comes on its last day and
  the period of the reply also runs in the férias; if it is suspended, the two last days may be the
  same.
* Art. 79-D n.º 3: the MP's vista applies only if it is not the appellant.
* Art. 107 n.º 5: effects run from the res judicata, not from publication.

## Findings
None.

## Left out
Art. 20 n.º 2 (oath text, nothing computable beyond the wording); art. 26 n.º 1 (reference to STJ rules); art. 62 n.º 2
cross-references' content (arts. 51 n.º 3, 52 n.º 2); art. 77 n.º 1 and 3 (composition of conference, "questão simples" judgment);
art. 79 n.º 1; art. 79-D n.º 2, 4, 5, 6, 7; art. 90 n.º 2 evidence steps; art. 91-C n.º 3 (adaptation of art. 102-B);
art. 97 n.º 1, 5; art. 103-A n.º 2; art. 107 n.º 3; art. 111 n.º 2.
-/

namespace Law.Acts.Lei_28_1982.P006

open Law.Prazos (Cal cpcEnd ccEnd addC_mono_s roll_mono roll_ge roll_self)

/-- `event` is not before `start` nor after the last day `last`. -/
def noPrazo (start event last : Nat) : Prop := start ≤ event ∧ event ≤ last

instance (a b c : Nat) : Decidable (noPrazo a b c) := by
  unfold noPrazo
  infer_instance

/-- Source: Lei 28/1982 [corpo] art. 56 n.ºs 1 to 4 (vigor 1998-02-27). Last day of `dias`
consecutive days in secções III and IV: suspended in the férias judiciais, 10 more days when the act
concerns an organ or entity seated outside the mainland, end moved if the Tribunal is closed. -/
def fimFiscalizacao (C : Cal) (foraDoContinente : Bool) (inicio dias : Nat) : Nat :=
  cpcEnd C false inicio (dias + if foraDoContinente then 10 else 0)

/-- Source: Lei 28/1982 [corpo] art. 43 n.ºs 1 and 3 to 5 (vigor 2015-04-11). How the férias
judiciais act on a period of an appeal. -/
inductive RegimeFerias where
  /-- n.º 1: the period is suspended in the férias. -/
  | suspende
  /-- It runs in the férias. n.º 3: appeals in criminal matters in which an interested party is
  detained or imprisoned without a final conviction; n.º 5: by order of the relator, at the request
  of an interested party, when the decision came from proceedings that their law calls urgent. -/
  | corre
  /-- n.º 4: pleadings or answers of the interested parties detained or imprisoned, suspended in
  August, unless the relator orders otherwise; the party may still act in that month. -/
  | suspendeEmAgosto
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 43 n.ºs 1 and 3 to 5 (vigor 2015-04-11) and art. 69 (vigor
1900-01-01); Lei 41/2013 [anexo] art. 138. Last day of `dias` days of an appeal. -/
def fimRecurso (C : Cal) (r : RegimeFerias) (inicio dias : Nat) : Nat :=
  match r with
  | .suspende => cpcEnd C false inicio dias
  | .corre => cpcEnd C true inicio dias
  | .suspendeEmAgosto =>
    cpcEnd { C with fer := fun n => (Law.Date.ofDays n).m == 8 } false inicio dias

/-- Source: Lei 28/1982 [corpo] art. 43 n.º 2 (vigor 2015-04-11); Lei 41/2013 [anexo] art. 138 n.ºs
1 to 3 (vigor 1900-01-01). Last day of `dias` days in the other proceedings: no férias judiciais. -/
def fimOutroProcesso (C : Cal) (inicio dias : Nat) : Nat := cpcEnd C true inicio dias

/-- 30 days from Friday 10 July 2026 end on 25 September if suspended in the férias, on 10 August if
they run, and on 9 September if suspended only in August. -/
theorem ferias_exemplo :
    let s := Law.Date.toDays ⟨2026, 7, 10⟩
    fimRecurso Law.Prazos.pt .suspende s 30 = Law.Date.toDays ⟨2026, 9, 25⟩ ∧
      fimRecurso Law.Prazos.pt .corre s 30 = Law.Date.toDays ⟨2026, 8, 10⟩ ∧
      fimRecurso Law.Prazos.pt .suspendeEmAgosto s 30 = Law.Date.toDays ⟨2026, 9, 9⟩ := by
  decide +kernel

/-! ## Art. 15 -/

/-- Source: Lei 28/1982 [corpo] art. 15 (vigor 1900-01-01). The list of candidates is organised at the latest 2 days before the election meeting. -/
def relationOrganisedInTime (organised meeting : Nat) : Prop := organised + 2 ≤ meeting

/-! ## Art. 20 -/

/-- Source: Lei 28/1982 [corpo] art. 20 n.º 1; DL 47344/1966 [anexo] arts. 279 and 296 (vigor
1900-01-01). A judge takes office before the President of the Republic within 10 days of the
publication of the election or co-optation. -/
def takesOfficeInTime (C : Cal) (publication posse : Nat) : Prop :=
  noPrazo publication posse (ccEnd C publication 10)

/-! ## Art. 26 -/

/-- Source: Lei 28/1982 [corpo] art. 26 n.º 2 (vigor 1998-02-27). Criminal proceedings against an accused judge for a crime in office may continue only if the Assembleia da República deliberates so. -/
def proceedingMayContinue (accused crimeInOffice arAuthorises : Bool) : Prop :=
  (accused = true ∧ crimeInOffice = true) → arAuthorises = true

/-- Source: Lei 28/1982 [corpo] art. 26 n.º 3 (vigor 1998-02-27). When the AR authorises the continuation (n.º 2 case), the Tribunal suspends the judge. -/
def mustSuspendAfterAuthorisation (accused crimeInOffice arAuthorises : Bool) : Bool :=
  accused && crimeInOffice && arAuthorises

/-- Outcome of the suspension question for a crime unrelated to the office. -/
inductive Suspension where
  | notApplicable | courtDecides | mandatory
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 26 n.º 4 (vigor 1998-02-27). Accusation for a crime unrelated to office: the Tribunal decides on suspension, which is mandatory for a wilful crime with maximum prison term above 3 years (36 months, strict). -/
def suspensionForOtherCrime (accusedUnrelated wilful : Bool) (maxPrisonMonths : Nat) : Suspension :=
  if accusedUnrelated then
    (if wilful && decide (36 < maxPrisonMonths) then .mandatory else .courtDecides)
  else .notApplicable

theorem suspension_threshold_strict :
    suspensionForOtherCrime true true 36 = .courtDecides ∧
    suspensionForOtherCrime true true 37 = .mandatory ∧
    suspensionForOtherCrime true false 600 = .courtDecides := by decide

/-! ## Art. 31 -/

/-- Judges holding a representation office. -/
inductive Office where
  | president | vicePresident
  deriving DecidableEq, Repr

/-- Counties in art. 32 n.º 1. -/
def lisbonAreaCounties : List String :=
  ["Lisboa", "Oeiras", "Cascais", "Loures", "Sintra", "Vila Franca de Xira", "Almada", "Seixal", "Barreiro", "Amadora"]

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 1 and 3 (vigor 1998-02-27). Representation subsidy as a rate of the salary: 20 % for the president, 15 % for the vice-president (milli-percent). -/
def representationRate : Office → Law.Rate
  | .president => 20000
  | .vicePresident => 15000

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 1 and 3 (vigor 1998-02-27). Representation subsidy, exact, in units of 10⁻⁵ cent. -/
def representationSubsidy (o : Office) (salary : Law.Cents) : Int := Law.scaled salary (representationRate o)

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 1 and 3 (vigor 1998-02-27). Both president and vice-president are entitled to an official car. -/
def officialCar (_ : Office) : Bool := true

/-- Source: Lei 28/1982 [corpo] art. 31 n.º 2 and 3 (vigor 1998-02-27). Additional subsidy of the ministers' amount when the holder does not habitually reside in any county of art. 32 n.º 1. -/
def extraMinisterSubsidy (_ : Office) (residence : String) (ministerSubsidy : Law.Cents) : Law.Cents :=
  if residence ∈ lisbonAreaCounties then 0 else ministerSubsidy

theorem vice_subsidy_less (s : Int) (hs : 0 < s) :
    representationSubsidy .vicePresident s < representationSubsidy .president s := by
  simp [representationSubsidy, representationRate, Law.scaled]; omega

/-! ## Art. 32 -/

/-- Source: Lei 28/1982 [corpo] art. 32 n.º 1 and 2 (vigor 1989-09-12). Allowance (in thirds of a cent) = session days attended plus 2 days per week; full amount (3 thirds) if resident outside the listed counties, one third if inside. -/
def allowanceThirds (residence : String) (dailyAllowance : Law.Cents) (sessionDays weeks : Nat) : Int :=
  let days : Int := (sessionDays + 2 * weeks : Nat)
  if residence ∈ lisbonAreaCounties then dailyAllowance * days else 3 * dailyAllowance * days

/-- Source: Lei 28/1982 [corpo] art. 32 n.º 3 (vigor 1989-09-12). Weekly reimbursement of own-car trips Lisbon-residence for judges living outside the listed counties, once a week, for court functioning reasons. -/
def weeklyTravelReimbursable (residence : String) (ownCar needForCourt : Bool) (tripsThisWeek : Nat) : Prop :=
  residence ∉ lisbonAreaCounties ∧ ownCar = true ∧ needForCourt = true ∧ tripsThisWeek ≤ 1

/-- Source: Lei 28/1982 [corpo] art. 32 n.º 4 (vigor 1989-09-12). Judges living in the listed counties other than Lisboa, using own car between residence and Tribunal, are reimbursed per kilometre actually travelled. -/
def localTravelReimbursable (residence : String) (ownCar : Bool) : Prop :=
  residence ∈ lisbonAreaCounties ∧ residence ≠ "Lisboa" ∧ ownCar = true

theorem outside_is_triple_inside (r r' : String) (hr : r ∉ lisbonAreaCounties) (hr' : r' ∈ lisbonAreaCounties)
    (a : Law.Cents) (d w : Nat) : allowanceThirds r a d w = 3 * allowanceThirds r' a d w := by
  simp [allowanceThirds, hr, hr', Int.mul_assoc]

theorem lisboa_no_local_reimbursement : ¬ localTravelReimbursable "Lisboa" true := by
  simp [localTravelReimbursable]

/-! ## Art. 62 -/

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 1 (vigor 1998-02-27). Requests under art. 281 n.º 1 a)-c) CRP have no time limit. -/
def requestTimely (_filed : Nat) : Prop := True

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 2 and art. 56 (vigor 1998-02-27). The registry records
and presents the request to the president within 5 days. -/
def registryInTime (C : Cal) (received presented : Nat) : Prop :=
  noPrazo received presented (fimFiscalizacao C false received 5)

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 2 and art. 56 (vigor 1998-02-27). The president decides
on admission (or uses the powers of art. 51 n.º 3 / 52 n.º 2) within 10 days. -/
def presidentDecidesInTime (C : Cal) (presented decided : Nat) : Prop :=
  noPrazo presented decided (fimFiscalizacao C false presented 10)

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 3 and art. 56 (vigor 1998-02-27). The applicant supplies
deficiencies within 10 days, plus the dilação if seated outside the mainland. -/
def deficienciesSuppliedInTime (C : Cal) (foraDoContinente : Bool) (notified supplied : Nat) :
    Prop :=
  noPrazo notified supplied (fimFiscalizacao C foraDoContinente notified 10)

/-- Source: Lei 28/1982 [corpo] art. 62 n.º 2 and art. 56 (vigor 1998-02-27). Latest date for the
president's decision from receipt by the registry: the 10 days run from the end of the 5. -/
def latestAdmissionDecision (C : Cal) (received : Nat) : Nat :=
  fimFiscalizacao C false (fimFiscalizacao C false received 5) 10

/-- A later start never ends earlier. -/
theorem fimFiscalizacao_mono (C : Cal) (b : Bool) {s s' : Nat} (h : s ≤ s') (n : Nat) :
    fimFiscalizacao C b s n ≤ fimFiscalizacao C b s' n := by
  simp only [fimFiscalizacao, cpcEnd, Bool.false_eq_true, ↓reduceIte]
  exact roll_mono _ (addC_mono_s _ h _)

/-- If both periods of n.º 2 are kept, the decision comes by `latestAdmissionDecision`. -/
theorem decision_by_latest (C : Cal) (r p d : Nat) (h1 : registryInTime C r p)
    (h2 : presidentDecidesInTime C p d) : d ≤ latestAdmissionDecision C r :=
  Nat.le_trans h2.2 (fimFiscalizacao_mono C false h1.2 10)

/-! ## Art. 75-A -/

/-- Paragraph letters of art. 70 n.º 1 (recurso de constitucionalidade). -/
inductive Alinea where
  | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Content of a notice of appeal. -/
structure Notice where
  alinea : Alinea
  indicatesAlinea : Bool
  indicatesNorm : Bool
  indicatesViolatedNorm : Bool
  indicatesProceduralPiece : Bool
  identifiesPriorDecision : Bool

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 1 to 4 (vigor 1998-02-27). The notice has every required element: alínea and norm (all); violated norm and procedural piece (b, f); prior decision (g, h). -/
def Notice.complete (n : Notice) : Prop :=
  n.indicatesAlinea = true ∧ n.indicatesNorm = true ∧
  ((n.alinea = .b ∨ n.alinea = .f) → n.indicatesViolatedNorm = true ∧ n.indicatesProceduralPiece = true) ∧
  ((n.alinea = .g ∨ n.alinea = .h) → n.identifiesPriorDecision = true)

instance (n : Notice) : Decidable n.complete := by unfold Notice.complete; infer_instance

/-- Who invited the applicant to complete the notice. -/
inductive Inviter where
  | judge | relator
  deriving DecidableEq, Repr

/-- Result of the procedure on the notice. -/
inductive Outcome where
  | proceeds | invite | deserto | noConsequenceStated
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 5 (vigor 1998-02-27). Period (days) for the applicant to give the missing indications. -/
def inviteDays : Nat := 10

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 5 to 7 (vigor 1998-02-27). Incomplete notice: invitation (by the judge, or by the relator if the judge did not); relator's invitation unanswered makes the appeal deserted. -/
def noticeOutcome (n : Notice) (invitation : Option Inviter) (responded : Bool) : Outcome :=
  if n.complete then .proceeds
  else match invitation with
    | none => .invite
    | some who =>
      if responded then .proceeds
      else if who = .relator then .deserto else .noConsequenceStated

theorem incomplete_unanswered_relator_deserto (n : Notice) (h : ¬ n.complete) :
    noticeOutcome n (some .relator) false = .deserto := by
  simp [noticeOutcome, h]

/-- Source: Lei 28/1982 [corpo] art. 75-A n.º 5 (vigor 1998-02-27), art. 43 and art. 69. The
answer to the invitation is in time if within 10 days. -/
def answerInTime (C : Cal) (r : RegimeFerias) (invited answered : Nat) : Prop :=
  noPrazo invited answered (fimRecurso C r invited inviteDays)

/-! ## Art. 77 -/

/-- Source: Lei 28/1982 [corpo] art. 77 n.º 2 (vigor 1998-02-27). Days of vista in a complaint: 10 for the relator, 5 for the Ministério Público and the other judges. -/
def reclamationVistaDays (isRelator : Bool) : Nat := if isRelator then 10 else 5

/-- Source: Lei 28/1982 [corpo] art. 77 n.º 4 (vigor 1998-02-27). The decision on the complaint cannot be challenged. -/
def reclamationDecisionAppealable : Bool := false

/-- Source: Lei 28/1982 [corpo] art. 77 n.º 4 (vigor 1998-02-27). A decision revoking the refusal is res judicata on the admissibility of the appeal. -/
def reclamationResJudicata (revokesRefusal : Bool) : Bool := revokesRefusal

/-! ## Art. 79 -/

/-- Source: Lei 28/1982 [corpo] art. 79 n.º 2 (vigor 1998-02-27). Briefs: 30 days from notification; in appeals of art. 43 n.º 3 to 5 the relator fixes a period between 10 and 20 days (inclusive). -/
def briefPeriodValid (art43Appeal : Bool) (days : Nat) : Prop :=
  if art43Appeal then 10 ≤ days ∧ days ≤ 20 else days = 30

instance (b : Bool) (d : Nat) : Decidable (briefPeriodValid b d) := by unfold briefPeriodValid; infer_instance

/-- Source: Lei 28/1982 [corpo] art. 79 n.º 2 (vigor 1998-02-27), art. 43 and art. 69. A brief is
filed in time if within the applicable period from notification. -/
def briefInTime (C : Cal) (r : RegimeFerias) (notified filed days : Nat) : Prop :=
  noPrazo notified filed (fimRecurso C r notified days)

theorem art43_brief_shorter (d : Nat) (h : briefPeriodValid true d) : d < 30 := by
  simp [briefPeriodValid] at h; omega

/-! ## Art. 79-A -/

/-- Source: Lei 28/1982 [corpo] art. 79-A n.º 1 (vigor 1998-02-27). The president may, with the Tribunal's agreement, send the judgment to the plenary if needed to avoid divergence or justified by the nature of the question. -/
def plenaryReferralValid (presidentDetermines tribunalAgrees avoidsDivergence natureJustifies : Bool) : Prop :=
  presidentDetermines = true ∧ tribunalAgrees = true ∧ (avoidsDivergence = true ∨ natureJustifies = true)

/-- Source: Lei 28/1982 [corpo] art. 79-A n.º 1 and 3 (vigor 1998-02-27). Days of vista for each judge who has not yet examined the case: 10 (none fixed here for complaints under art. 77, where art. 77 n.º 2 applies). -/
def plenaryVistaDays (isReclamation : Bool) : Option Nat := if isReclamation then none else some 10

/-- Source: Lei 28/1982 [corpo] art. 79-A n.º 2 (vigor 1998-02-27). Timing: in criminal appeals before the distribution; otherwise up to the moment the case is ordered into the table. -/
def plenaryTimingOk (criminal : Bool) (t distribution tabela : Nat) : Prop :=
  if criminal then t < distribution else t ≤ tabela

instance (c : Bool) (a b d : Nat) : Decidable (plenaryTimingOk c a b d) := by unfold plenaryTimingOk; infer_instance

theorem criminal_window_inside (t dist tab : Nat) (h : dist ≤ tab) (hc : plenaryTimingOk true t dist tab) :
    plenaryTimingOk false t dist tab := by
  simp only [plenaryTimingOk] at *; simp at *; omega

theorem noncriminal_after_distribution_allowed :
    plenaryTimingOk false 5 3 7 ∧ ¬ plenaryTimingOk true 5 3 7 := by decide

/-! ## Art. 79-B -/

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 3 (vigor 1998-02-27). Periods are halved in cases of art. 43 n.º 3 and 5 and in cases on personal rights, freedoms and guarantees. -/
def halved (art43n3or5 personalRights : Bool) : Bool := art43n3or5 || personalRights

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 1 and 3 (vigor 1998-02-27). Days of vista for each section judge: 10, halved (5) in priority cases. -/
def sectionVistaDays (priority : Bool) : Nat := if priority then 5 else 10

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 1 and 3 (vigor 1998-02-27). Relator's period for the memorandum or draft ruling: 30 days, 15 in priority cases. -/
def relatorMemoDays (priority : Bool) : Nat := if priority then 15 else 30

/-- Source: Lei 28/1982 [corpo] art. 79-B n.º 2 and 3 (vigor 1998-02-27). Period to write the ruling after the discussion: 30 days, 15 in priority cases. -/
def rulingDays (priority : Bool) : Nat := if priority then 15 else 30

theorem priority_halves :
    2 * sectionVistaDays true = sectionVistaDays false ∧ 2 * relatorMemoDays true = relatorMemoDays false ∧
    2 * rulingDays true = rulingDays false := by decide

/-! ## Art. 79-D -/

/-- Source: Lei 28/1982 [corpo] art. 79-D n.º 1 (vigor 1989-09-12). Appeal to the plenary lies when a section's judgment diverges from a previous section's on the same norm. -/
def plenaryAppealLies (divergentJudgment : Bool) : Bool := divergentJudgment

/-- Source: Lei 28/1982 [corpo] art. 79-D n.º 1 (vigor 1989-09-12). The appeal is obligatory for the Ministério Público when it takes part as appellant or respondent. -/
def plenaryAppealObligatoryForMP (mpIsAppellant mpIsRespondent : Bool) : Bool := mpIsAppellant || mpIsRespondent

/-- Source: Lei 28/1982 [corpo] art. 79-D n.º 3 (vigor 1989-09-12). After the briefing period: vista to the MP for 10 days if it is not the appellant, then 5 days to all judges. -/
def plenaryVistaSchedule (mpIsAppellant : Bool) : List Nat := if mpIsAppellant then [5] else [10, 5]

theorem plenary_vista_total (b : Bool) : (plenaryVistaSchedule b).sum = if b then 5 else 15 := by
  cases b <;> rfl

/-! ## Art. 90 -/

/-- Applicants for the verification of loss of the President's office. -/
inductive Requester where
  | presidentAR | other
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 90 n.º 1 (vigor 1998-02-27). Only the President of the Assembleia da República requests the verification of loss of office. -/
def canRequestLoss (r : Requester) : Prop := r = .presidentAR

/-- Source: Lei 28/1982 [corpo] art. 90 n.º 2 (vigor 1998-02-27) and art. 43 n.º 2. The Tribunal
meets in plenary within 2 days of the request. -/
def plenaryMeetsInTime (C : Cal) (request session : Nat) : Prop :=
  noPrazo request session (fimOutroProcesso C request 2)

/-! ## Art. 91-C -/

/-- Applicants for verification of loss of an MEP's mandate. -/
inductive Applicant where
  | mep | party | procuradorGeral | other
  deriving DecidableEq, Repr

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 1 (vigor 2022-01-09). Standing: any MEP; a party represented in the European Parliament or that elected MEPs in the current mandate; the Procurador-Geral da República. -/
def hasStandingMEP (a : Applicant) (partyRepresented partyElectedThisMandate : Bool) : Prop :=
  match a with
  | .mep => True
  | .party => partyRepresented = true ∨ partyElectedThisMandate = true
  | .procuradorGeral => True
  | .other => False

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 2 (vigor 2022-01-09) and art. 43 n.º 2. The case is
distributed and registered within 5 days. -/
def distributedInTime (C : Cal) (filed registered : Nat) : Prop :=
  noPrazo filed registered (fimOutroProcesso C filed 5)

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 2 (vigor 2022-01-09) and art. 43 n.º 2. The MEP
answers within 20 days of notification. -/
def mepAnswersInTime (C : Cal) (notified answered : Nat) : Prop :=
  noPrazo notified answered (fimOutroProcesso C notified 20)

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 3 (vigor 2022-01-09) and art. 43 n.º 2. The Tribunal
decides within 20 days from the end of the investigative steps. -/
def tribunalDecidesInTime (C : Cal) (investigationEnd decided : Nat) : Prop :=
  noPrazo investigationEnd decided (fimOutroProcesso C investigationEnd 20)

/-- Source: Lei 28/1982 [corpo] art. 91-C n.º 4 (vigor 2022-01-09). A final decision verifying the loss is communicated to the European Parliament. -/
def mustCommunicateToEP (finalDecision verifiesLoss : Bool) : Bool := finalDecision && verifiesLoss

/-! ## Art. 97 -/

/-- Source: Lei 28/1982 [corpo] art. 97 n.º 2 (vigor 1998-02-27). Number of medical experts requested to verify the candidate's incapacity. -/
def expertsRequested : Nat := 3

/-- Source: Lei 28/1982 [corpo] art. 97 n.º 3 (vigor 1998-02-27) and art. 43 n.º 2. The plenary
verifies the death or appoints the experts within at most 1 day. -/
def plenaryActsInTime (C : Cal) (request acted : Nat) : Prop :=
  noPrazo request acted (fimOutroProcesso C request 1)

/-- Source: Lei 28/1982 [corpo] art. 97 n.º 4 (vigor 1998-02-27) and art. 43 n.º 2. The experts'
report is due in 1 day unless the Tribunal fixes another period. -/
def reportDeadline (C : Cal) (appointed : Nat) (fixedByTribunal : Option Nat) : Nat :=
  fimOutroProcesso C appointed (fixedByTribunal.getD 1)

/-- By default the report is due on the next day, if the Tribunal is open then. -/
theorem default_report_one_day (C : Cal) (a : Nat) (h : C.opn (a + 1) = true) :
    reportDeadline C a none = a + 1 := by
  simp [reportDeadline, fimOutroProcesso, cpcEnd, roll_self _ _ h]

/-! ## Art. 103-A and 111 -/

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 1 (vigor 2018-04-20) and art. 43 n.º 2. The
Ministério Público states its opinion within 10 days of vista. -/
def mpOpinionInTime103 (C : Cal) (vista opinion : Nat) : Prop :=
  noPrazo vista opinion (fimOutroProcesso C vista 10)

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 1 (vigor 2018-04-20) and art. 43 n.ºs 1 and 2.
Reading A: the appellant's reply falls in the same 10-day window as the MP's. -/
def replyInTimeConcurrent103 (C : Cal) (correEmFerias : Bool) (vista reply : Nat) : Prop :=
  noPrazo vista reply (cpcEnd C correEmFerias vista 10)

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 1 (vigor 2018-04-20) and art. 43 n.ºs 1 and 2.
Reading B: the appellant has 10 days counted from the MP's opinion. -/
def replyInTimeSequential103 (C : Cal) (correEmFerias : Bool) (opinion reply : Nat) : Prop :=
  noPrazo opinion reply (cpcEnd C correEmFerias opinion 10)

/-- Source: Lei 28/1982 [corpo] art. 103-A n.º 3 (vigor 2018-04-20). Appealing suspends the appealed decision. -/
def appealSuspends103 : Bool := true

/-- When the period of the reply also runs in the férias (`correEmFerias`), the two readings
differ for every vista: with the opinion on its last day, a reply on the last day of reading B is
late under reading A. If the period is suspended in the férias, the two last days may be the same.
-/
theorem reply_readings_differ (C : Cal) (vista : Nat) :
    ∃ opinion reply, mpOpinionInTime103 C vista opinion ∧
      replyInTimeSequential103 C true opinion reply ∧
      ¬ replyInTimeConcurrent103 C true vista reply := by
  have hg (s : Nat) : s + 10 ≤ cpcEnd C true s 10 := by
    simpa [cpcEnd] using roll_ge C.opn (s + 10)
  have h1 := hg vista
  have h2 := hg (cpcEnd C true vista 10)
  refine ⟨cpcEnd C true vista 10, cpcEnd C true (cpcEnd C true vista 10) 10, ?_, ?_, ?_⟩
  · exact ⟨by omega, Nat.le_refl _⟩
  · exact ⟨by omega, Nat.le_refl _⟩
  · simp only [replyInTimeConcurrent103, noPrazo]
    omega

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 1 (vigor 1900-01-01) and art. 43 n.º 2. The Ministério
Público states its opinion within 10 days of vista. -/
def mpOpinionInTime111 (C : Cal) (vista opinion : Nat) : Prop :=
  noPrazo vista opinion (fimOutroProcesso C vista 10)

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 1 (vigor 1900-01-01) and art. 43 n.º 2. Reading A of
the appellant's reply: the same 10-day window. -/
def replyInTimeConcurrent111 (C : Cal) (vista reply : Nat) : Prop :=
  noPrazo vista reply (fimOutroProcesso C vista 10)

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 1 (vigor 1900-01-01) and art. 43 n.º 2. Reading B of
the appellant's reply: 10 days from the MP's opinion. -/
def replyInTimeSequential111 (C : Cal) (opinion reply : Nat) : Prop :=
  noPrazo opinion reply (fimOutroProcesso C opinion 10)

/-- Source: Lei 28/1982 [corpo] art. 111 n.º 3 (vigor 1900-01-01). Appealing has suspensive effect. -/
def appealSuspends111 : Bool := true

/-! ## Art. 107 -/

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 1 (vigor 1900-01-01). The file is sent to the Ministério Público when, after notification, the Entidade para a Transparência finds non-compliance. -/
def sendsFileToMP (notified nonCompliance : Bool) : Bool := notified && nonCompliance

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 2 (vigor 1900-01-01) and art. 43 n.º 2. The declarant
answers the MP's request within 20 days of notification. -/
def declarantAnswersInTime (C : Cal) (notified answered : Nat) : Prop :=
  noPrazo notified answered (fimOutroProcesso C notified 20)

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 4 (vigor 1900-01-01). Exceptionally, further evidence before the Tribunal may be admitted (on request or ex officio) if it judges it indispensable. -/
def complementaryEvidenceAdmissible (exceptional requestedOrOfficio indispensable : Bool) : Prop :=
  exceptional = true ∧ requestedOrOfficio = true ∧ indispensable = true

/-- Source: Lei 28/1982 [corpo] art. 107 n.º 5 (vigor 1900-01-01). A decision ordering loss of mandate or dismissal takes effect from the date it becomes res judicata (not from publication). -/
def lossEffectiveDate (_publication resJudicata : Nat) : Nat := resJudicata

end Law.Acts.Lei_28_1982.P006
