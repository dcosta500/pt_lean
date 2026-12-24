import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DR 55/1980 (registos e notariado): central archive, inventory, appointments, transfers, exchanges,
# trainees, section heads, hierarchical complaints, transitional integration

## Articles formalized
DR 55/1980 [corpo] art. 15 (Porto central archive: yearly delivery deadline), 52 (inventory check on taking office,
30-day remittance of the auto), 67 (two-year bar after withdrawing from an appointment), 74 (interim holders: mandatory
candidacy, return of the titular), 75 (placement of the qualified interim holder without competition), 78 (one-year
bar on appointment/transfer and its exceptions; transfer for service convenience), 79 (permutas: conditions and
sanction), 119 (trainees), 125 (section heads of the Conservatória dos Registos Centrais), 138 (hierarchical complaint
against a refusal), 139 (complaint against an error in the bill), 140 (processing and decision of the complaint;
appeal to the court), 149 (transitional: first filling of new posts and integration of assalariados/praticantes).

## Modelling choices and readings
* Day periods are kept nominal (day number `s + n`, numbers as in `Date.toDays`): the regulation states no counting
  rule. The exception is art. 140 n.º 7, below. Periods in months/years use `Law.Prazos.addMonths`
  (CC 279 c), corresponding day or last day of the month).
  "Quarenta e oito horas" is 2 days.
* Classes of posts and personal classes are `Nat` with 1 = 1.ª classe (highest); "classe superior" is a smaller number.
* Judgment criteria ("justificação tida como aceitável", "conveniência de serviço, devidamente fundamentada",
  "qualidades para o desempenho do cargo", "força maior", "se as circunstâncias o exigirem", "casos devidamente
  justificados", "aproveitamento") are `Bool` inputs.
* Art. 67 n.º 2 "reduzir de um ano" is read as reducing the two-year bar by one year (to one year).
* Art. 75 n.º 1 / art. 78 n.º 2 "há mais de seis meses" is strict: the evaluation date is after start + 6 months.
* Art. 140 n.º 4: the vistos are read as successive (relator first, then each other vogal), so the visto phase lasts
  at most relator period + 5 days per other vogal; the relator's 15 days may be doubled to 30.
* Art. 140 n.º 7: no article says where the appeal is delivered, so it is an act in court and its
  end passes from a Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e) and 296).
  Two other readings: the appeal is delivered at the registry, or may be filed during the judicial
  holidays, and they do not count.
* Art. 140 n.º 7: "oito dias" is kept as eight days. The other reading: one week (Código Civil,
  art. 279 d)).
* Art. 149 n.º 2 "Terem 18 anos de idade" is read as at least 18. The reference date of the conditions of n.º 2 a)–c)
  is not stated; they are evaluated on the inputs given.
* Art. 119 n.º 4 refers to the conditions of art. 108 n.º 4 (outside the batch, not read): a `Bool` input.
  Art. 149 n.º 1 refers to the quadros of art. 88 n.º 1 (not read): the post being "new" is an input.

## Notes (not findings)
* Art. 140 n.º 5 sends the file to "a primeira sessão do conselho" with no deadline for that session, and art. 138
  n.º 4 sets no period for forwarding the complaint after the 48 hours: the whole procedure has no overall bound.
  `decisao_conselho_bound` bounds everything except the wait for the session.
* Art. 149 n.ºs 2 and 3 overlap: n.º 2 is discretionary ("podem ser integrados") and needs the curso geral and more
  than one year of practice; n.º 3 is mandatory ("são integrados") and needs neither the curso geral nor n.º 2's
  conditions but longer practice. `n2_not_n3` / `n3_not_n2` show neither route contains the other.
* Art. 79 n.º 1 is symmetric in the two officials (`permuta_symm`), as one would expect.
* Art. 78 n.º 3 limits a convenience transfer to a place of the same class (`conveniencia_mesma_classe`).

## Findings
None.

## Left out
Art. 15 n.ºs 1 and 3 (location of the archive; DG may order transfer of other books: competence only), art. 52
n.ºs 2 and 4 (auto in duplicate on plain paper, signatures: form), art. 138 n.ºs 1 and 3 and art. 139 n.º 4 (form and
place of filing), art. 140 n.º 3 and n.º 8 (distribution; reference to Código do Registo Predial art. 254, 257, 259),
art. 140 n.º 6 duty to state reasons when contrary to the opinion (kept as a field only), art. 149 n.º 4.
-/

namespace Law.Acts.DR_55_1980.P007

open Law Law.Prazos

/-- Anniversary-style addition of whole years (CC 279 c) via `addMonths`). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 15 — central archive of Porto -/

/-- Source: DR 55/1980 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Books closed in year `y` must be delivered to the
central archive by 31 January of year `y + 1`. -/
def deliveryDeadline (yearClosed : Nat) : Date := ⟨yearClosed + 1, 1, 31⟩

/-- Source: DR 55/1980 [corpo] art. 15 n.º 2 e n.º 4 (vigor 1900-01-01). Delivery on day `t` of books closed in
`yearClosed` is timely unless the director-general has ordered the archive to stop receiving books (n.º 4), in which
case there is no duty to deliver. Returns `true` when the duty is met or does not exist. -/
def deliveryOk (stopOrdered : Bool) (yearClosed : Nat) (t : Option Date) : Bool :=
  stopOrdered ||
    match t with
    | some d => decide (d ≤ deliveryDeadline yearClosed)
    | none => false

/-! ## Art. 52 — inventory check on taking office -/

/-- Who attends the inventory check. -/
inductive Witness | previousHolder | legalSubstitute | inspector | none
  deriving DecidableEq, Repr

/-- Source: DR 55/1980 [corpo] art. 52 n.ºs 1 e 3 (vigor 1900-01-01). The check is done before the previous holder;
if he cannot attend, before his legal substitute; where intervention of the responsible official is impossible
(death, incapacity, other reason) and the interested party asks, before an inspector designated by the director-general.
-/
def inventoryWitness (prevCanAttend substituteCanAttend impossible requested : Bool) : Witness :=
  if prevCanAttend then .previousHolder
  else if impossible then (if requested then .inspector else .none)
  else if substituteCanAttend then .legalSubstitute
  else .none

/-- Source: DR 55/1980 [corpo] art. 52 n.º 5 (vigor 1900-01-01). The conservador/notário must send the second copy
of the auto, with a detailed report on the service, to the DGRN within thirty days of taking office. -/
def autoRemittanceDeadline (posse : Nat) : Nat := posse + 30

/-- Source: DR 55/1980 [corpo] art. 52 n.º 5 (vigor 1900-01-01). Remittance on day `r` is timely. -/
def autoRemittanceOk (posse r : Nat) : Bool := decide (r ≤ autoRemittanceDeadline posse)

/-! ## Art. 67 — withdrawal from an appointment -/

/-- Ministerial decision under n.º 2. -/
inductive Relief | none | reduceOneYear | dispense
  deriving DecidableEq, Repr

/-- Source: DR 55/1980 [corpo] art. 67 n.ºs 1 e 2 (vigor 1900-01-01). Length in years of the bar on competing for
vacancies after withdrawing from an appointment: two years; the Minister, on an acceptable justification, may reduce
it by one year or waive it. Without an accepted justification no relief applies. -/
def barYears (justificationAccepted : Bool) (r : Relief) : Nat :=
  if justificationAccepted then
    match r with
    | .none => 2
    | .reduceOneYear => 1
    | .dispense => 0
  else 2

/-- Source: DR 55/1980 [corpo] art. 67 n.º 1 (vigor 1900-01-01). The withdrawn candidate may compete for a vacancy
opened on `opening` iff the opening is not within the bar following the withdrawal date. -/
def mayCompete (withdrawal opening : Date) (justificationAccepted : Bool) (r : Relief) : Bool :=
  decide (addYears withdrawal (barYears justificationAccepted r) ≤ opening)

theorem barYears_le_two (j : Bool) (r : Relief) : barYears j r ≤ 2 := by
  cases j <;> cases r <;> decide

/-! ## Art. 74 — interim holders -/

/-- Source: DR 55/1980 [corpo] art. 74 n.º 1 (vigor 1900-01-01). An interim holder with the habilitação but no
effective post is a mandatory candidate to every 3.ª classe post. -/
def mandatoryCandidate (hasHabilitacao isTitular : Bool) (postClass : Nat) : Bool :=
  hasHabilitacao && !isTitular && postClass == 3

/-- Outcome for the interim holder when the effective titular returns. -/
inductive OnReturn | adido | resumeOwnPost (deadline : Nat) | notCovered
  deriving DecidableEq, Repr

/-- Source: DR 55/1980 [corpo] art. 74 n.º 2 (vigor 1900-01-01). When the titular returns (day `t`), the qualified
interim holder becomes adido until placed elsewhere if he has no effective appointment yet; if he already has one he
resumes his functions within fifteen days. -/
def onTitularReturn (hasHabilitacao hasEffectiveAppointment : Bool) (t : Nat) : OnReturn :=
  if !hasHabilitacao then .notCovered
  else if hasEffectiveAppointment then .resumeOwnPost (t + 15)
  else .adido

/-! ## Art. 75 — vacancy of a post held by a qualified interim holder -/

structure Interim where
  licenciado : Bool
  hasHabilitacao : Bool
  /-- classification in the concurso de habilitação "não inferior a Bom". -/
  gradeAtLeastBom : Bool
  postClass : Nat
  interimStart : Date

/-- Source: DR 55/1980 [corpo] art. 75 n.º 1 (vigor 1900-01-01). "Há mais de seis meses", strict. -/
def moreThanSixMonths (start t : Date) : Bool := decide (addMonths start 6 < t)

/-- Source: DR 55/1980 [corpo] art. 75 n.º 1 (vigor 1900-01-01). When the post falls vacant on `t`, the qualified
interim holder is placed as effective in it, without competition, if the post is 3.ª classe and the interim has lasted
more than six months. -/
def placedWithoutCompetition (i : Interim) (t : Date) : Bool :=
  i.licenciado && i.hasHabilitacao && i.gradeAtLeastBom && i.postClass == 3 && moreThanSixMonths i.interimStart t

/-- Source: DR 55/1980 [corpo] art. 75 n.º 2 (vigor 1900-01-01). For a 1.ª or 2.ª classe post a competition is
opened (the interim may continue until effective filling if authorised by the Minister). -/
def competitionOpened (i : Interim) (t : Date) : Bool :=
  !placedWithoutCompetition i t

/-- Source: DR 55/1980 [corpo] art. 75 n.º 3 (vigor 1900-01-01). In equal circumstances, the interim holder has
preference for the post he occupies if the interim has lasted more than six months. -/
def interimPreference (equalCircumstances : Bool) (i : Interim) (t : Date) : Bool :=
  equalCircumstances && moreThanSixMonths i.interimStart t

/-- Source: DR 55/1980 [corpo] art. 75 n.º 5 (vigor 1900-01-01). Seniority for graduation in the quadro of an interim
who obtains effective appointment: effective service plus all interim service in the speciality. -/
def seniorityDays (effectiveDays interimDaysSpeciality : Nat) : Nat := effectiveDays + interimDaysSpeciality

/-- A 1.ª/2.ª classe post never yields placement without competition. -/
theorem no_direct_placement_higher_class (i : Interim) (t : Date) (h : i.postClass ≠ 3) :
    placedWithoutCompetition i t = false := by
  simp [placedWithoutCompetition, h]

/-! ## Art. 78 — one-year bar on appointment / transfer -/

structure MoveRequest where
  posse : Date
  date : Date
  /-- transfer for service convenience, duly reasoned (n.º 1). -/
  serviceConvenience : Bool
  /-- requested move to a post of the requester's personal class while placed in a lower class (n.º 2). -/
  toOwnClassFromLower : Bool
  /-- move to a post held interim for more than six months during the titular's impediment (n.º 2). -/
  toPostHeldInterimOverSixMonths : Bool

/-- Source: DR 55/1980 [corpo] art. 78 n.ºs 1 e 2 (vigor 1990-03-22). Appointment or transfer before one year after
taking office is barred, except a reasoned transfer for service convenience, a requested move to a post of the
requester's personal class from a lower-class post, or a move to a post held interim for more than six months. -/
def moveAllowed (m : MoveRequest) : Bool :=
  decide (addYears m.posse 1 ≤ m.date) || m.serviceConvenience || m.toOwnClassFromLower ||
    m.toPostHeldInterimOverSixMonths

/-- Source: DR 55/1980 [corpo] art. 78 n.º 3 (vigor 1990-03-22). A transfer for service convenience requires a
reasoned proposal of the DGRN and a target post of the same class and of income not lower than the current one. -/
def convenienceTransferValid (dgrnProposal : Bool) (fromClass toClass : Nat) (fromIncome toIncome : Cents) : Bool :=
  dgrnProposal && fromClass == toClass && decide (fromIncome ≤ toIncome)

theorem conveniencia_mesma_classe (p : Bool) (a b : Nat) (x y : Cents)
    (h : convenienceTransferValid p a b x y = true) : a = b := by
  simp [convenienceTransferValid] at h
  exact h.1.2

/-! ## Art. 79 — permutas -/

structure Official where
  age : Nat
  /-- years of effective service in the current post -/
  yearsInPost : Nat
  /-- category (class) of the post held, 1 = highest -/
  postClass : Nat
  /-- personal class, 1 = highest -/
  personalClass : Nat
  /-- undertakes not to leave the new post for three years save force majeure -/
  commitsThreeYears : Bool

/-- Source: DR 55/1980 [corpo] art. 79 n.º 1 a)-e) (vigor 1900-01-01). Conditions for each requester: under 65,
at least two years of effective service in the current post, personal class equal or superior to the post's class,
three-year commitment. -/
def individualOk (o : Official) : Bool :=
  decide (o.age < 65) && decide (2 ≤ o.yearsInPost) && decide (o.personalClass ≤ o.postClass) && o.commitsThreeYears

/-- Source: DR 55/1980 [corpo] art. 79 n.º 1 (vigor 1900-01-01). The Minister may authorise an exchange between
officials of the same quadro if both satisfy a), b), d), e) and their posts are of the same category (c). -/
def permutaAuthorisable (sameQuadro : Bool) (a b : Official) : Bool :=
  sameQuadro && individualOk a && individualOk b && a.postClass == b.postClass

/-- Source: DR 55/1980 [corpo] art. 79 n.º 2 (vigor 1900-01-01). Whoever gives or offers money or other values to
obtain the exchange, and whoever accepts it to consent, incurs demissão after disciplinary proceedings. -/
def demissaoForPermutaBribe (gaveOrOffered accepted : Bool) : Bool := gaveOrOffered || accepted

theorem permuta_symm (q : Bool) (a b : Official) :
    permutaAuthorisable q a b = permutaAuthorisable q b a := by
  unfold permutaAuthorisable
  have : (a.postClass == b.postClass) = (b.postClass == a.postClass) := by
    rw [Bool.eq_iff_iff, beq_iff_eq, beq_iff_eq]; exact ⟨Eq.symm, Eq.symm⟩
  rw [this]; cases individualOk a <;> cases individualOk b <;> cases q <;> rfl

/-! ## Art. 119 — trainees -/

/-- Source: DR 55/1980 [corpo] art. 119 n.ºs 1 e 3 (vigor 1900-01-01). A traineeship may be authorised for holders
of at least the curso geral dos liceus and cannot exceed one year. -/
def traineeshipValid (hasCursoGeral : Bool) (start finish : Date) : Bool :=
  hasCursoGeral && decide (finish ≤ addYears start 1)

/-- Source: DR 55/1980 [corpo] art. 119 n.º 4 (vigor 1900-01-01). Trainees with the 7.º ano dos liceus (or equivalent)
may compete for terceiro-ajudante under the conditions of art. 108 n.º 4 (input). -/
def mayCompeteTerceiroAjudante (has7Ano conditions108n4 : Bool) : Bool := has7Ano && conditions108n4

/-- Source: DR 55/1980 [corpo] art. 119 n.ºs 5 e 6 (vigor 1900-01-01). The trainee loses the value of the
traineeship against candidates with more recent traineeships if, one year after its end (`t` is the evaluation date),
he has not applied to the competitions opened, or if, once appointed, he withdrew. -/
def losesTraineeshipValue (finish t : Date) (appliedWithinYear withdrewAfterAppointment : Bool) : Bool :=
  (decide (addYears finish 1 ≤ t) && !appliedWithinYear) || withdrewAfterAppointment

/-! ## Art. 125 — section heads of the Conservatória dos Registos Centrais -/

/-- Source: DR 55/1980 [corpo] art. 125 n.º 1 (vigor 1900-01-01). Eligible: primeiro-ajudante with at least three
years of effective service classified Bom and qualities attested by the conservador. -/
def chefeSeccaoEligible (primeiroAjudante : Bool) (yearsServiceBom : Nat) (attested : Bool) : Bool :=
  primeiroAjudante && decide (3 ≤ yearsServiceBom) && attested

/-- Source: DR 55/1980 [corpo] art. 125 n.º 2 (vigor 1900-01-01). The appointment is provisional for three years;
it may become definitive by ministerial despacho on a reasoned proposal of the director-general, after those years. -/
def mayBecomeDefinitive (appointed t : Date) (proposal despacho : Bool) : Bool :=
  decide (addYears appointed 3 ≤ t) && proposal && despacho

/-! ## Art. 138–140 — hierarchical complaints -/

/-- Source: DR 55/1980 [corpo] art. 138 n.º 2 (vigor 1900-01-01). The complaint against a refusal must be filed within
sixty days of the interested party's knowledge of the despacho. -/
def refusalComplaintDeadline (knowledge : Nat) : Nat := knowledge + 60

/-- Source: DR 55/1980 [corpo] art. 138 n.º 2 (vigor 1900-01-01). The despacho must be communicated within three
days after the decision. -/
def refusalNoticeDeadline (decision : Nat) : Nat := decision + 3

/-- Source: DR 55/1980 [corpo] art. 138 n.º 4 (vigor 1900-01-01). If the official does not repair his decision
within forty-eight hours of the filing, he must forward the complaint to the Direcção-Geral. -/
def mustForward (filed : Nat) (repairedOn : Option Nat) : Bool :=
  match repairedOn with
  | some r => decide (filed + 2 < r)
  | none => true

/-- Source: DR 55/1980 [corpo] art. 139 n.º 1 (vigor 1900-01-01). An oral complaint against an error in the bill is
timely before payment or within eight days after it. -/
def billComplaintTimely (payment : Option Nat) (t : Nat) : Bool :=
  match payment with
  | none => true
  | some p => decide (t ≤ p + 8)

/-- Source: DR 55/1980 [corpo] art. 139 n.ºs 2 e 3 (vigor 1900-01-01). After rejection, if the party declares his
non-conformity he gets a dated note; the complaint to the director-general is timely within five days of the note. -/
def billHierarchicalTimely (noteDate t : Nat) : Bool := decide (t ≤ noteDate + 5)

/-- Source: DR 55/1980 [corpo] art. 140 n.ºs 1 e 2 (vigor 1900-01-01). Technical services submit the file within
eight days of receipt; the director-general rules (or sends to the conselho técnico) in the three following days. -/
def firstDespachoDeadline (received : Nat) : Nat := received + 8 + 3

/-- Source: DR 55/1980 [corpo] art. 140 n.º 4 (vigor 1900-01-01). Visto period of the relator: fifteen days,
extendable to double (thirty) in duly justified cases. -/
def relatorVisto (extended : Bool) : Nat := if extended then 2 * 15 else 15

/-- Source: DR 55/1980 [corpo] art. 140 n.º 4 (vigor 1900-01-01). Total visto phase, successive vistos: relator plus
five days for each of the `others` remaining vogais. -/
def vistoPhase (extended : Bool) (others : Nat) : Nat := relatorVisto extended + 5 * others

/-- Source: DR 55/1980 [corpo] art. 140 n.ºs 5 e 6 (vigor 1900-01-01). After the opinion given at the first session
(day `session`, not bounded by the text), the director-general decides within forty-eight hours. -/
def finalDecisionDeadline (session : Nat) : Nat := session + 2

/-- Source: DR 55/1980 [corpo] art. 140 n.º 6 (vigor 1900-01-01). The final despacho must state reasons when it is
contrary to the opinion of the conselho. -/
def reasonsRequired (contraryToOpinion : Bool) : Bool := contraryToOpinion

/-- Source: DR 55/1980 [corpo] art. 140 n.º 7 (vigor 1900-01-01). No appeal lies from the director-general's
despacho; if it is unfavourable, the party may, within eight days of receiving its communication, appeal the
conservador's or notário's initial decision to the tribunal da comarca. -/
def courtAppealTimely (unfavourable : Bool) (received t : Nat) : Bool :=
  unfavourable && decide (t ≤ ccEndJuizo calendario (received + 8) 0)

/-- The eight days end on 22 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (fun d : Date =>
    courtAppealTimely true (Date.toDays ⟨2025, 7, 14⟩) d.toDays) = [true, false] := by
  decide +kernel

/-- Latest day the visto phase can end, from receipt of the complaint, when the conselho is heard. -/
def vistosEndBound (received others : Nat) : Nat :=
  firstDespachoDeadline received + vistoPhase true others

/-- Every period of art. 140 except the wait for the conselho's first session is bounded: the vistos end at most
`11 + 30 + 5·others` days after receipt. -/
theorem decisao_conselho_bound (received others : Nat) (ext : Bool) :
    firstDespachoDeadline received + vistoPhase ext others ≤ received + 41 + 5 * others := by
  cases ext <;> simp [firstDespachoDeadline, vistoPhase, relatorVisto] <;> omega

/-! ## Art. 149 — transitional rules -/

/-- Source: DR 55/1980 [corpo] art. 149 n.º 1 (vigor 1983-01-17). New ajudante posts of the quadros of art. 88 n.º 1
may be filled first without competition by officials of the same office meeting the legal requirements, on DGRN
proposal. -/
def firstFillingWithoutCompetition (newPost sameOffice meetsRequirements dgrnProposal : Bool) : Bool :=
  newPost && sameOffice && meetsRequirements && dgrnProposal

structure Assalariado where
  /-- years of practice at the publication of DL 519-F2/79 -/
  practiceYears : Nat
  /-- practice with (good) results attested / proven -/
  goodResults : Bool
  age : Nat
  cursoGeral : Bool
  cicloPreparatorio : Bool
  escolaridadeObrigatoria : Bool
  types : Bool

/-- Source: DR 55/1980 [corpo] art. 149 n.º 2 (vigor 1983-01-17). May be integrated as escriturário without
competition: more than one year of practice with results attested, aged 18, curso geral dos liceus, typing. -/
def n2Eligible (a : Assalariado) : Bool :=
  decide (1 < a.practiceYears) && a.goodResults && decide (18 ≤ a.age) && a.cursoGeral && a.types

/-- Source: DR 55/1980 [corpo] art. 149 n.º 3 (vigor 1983-01-17). Integrated without competition: aged 18, typing,
and either three years of practice with good results and the ciclo preparatório, or six years of practice and
compulsory schooling. -/
def n3Integrated (a : Assalariado) : Bool :=
  decide (18 ≤ a.age) && a.types && a.goodResults &&
    ((decide (3 ≤ a.practiceYears) && a.cicloPreparatorio) ||
     (decide (6 ≤ a.practiceYears) && a.escolaridadeObrigatoria))

/-- Two years of practice and the curso geral: only the discretionary route of n.º 2. -/
theorem n2_not_n3 : ∃ a : Assalariado, n2Eligible a = true ∧ n3Integrated a = false :=
  ⟨⟨2, true, 18, true, true, true, true⟩, by decide, by decide⟩

/-- Six years of practice and compulsory schooling, no curso geral: only the mandatory route of n.º 3. -/
theorem n3_not_n2 : ∃ a : Assalariado, n3Integrated a = true ∧ n2Eligible a = false :=
  ⟨⟨6, true, 18, false, false, true, true⟩, by decide, by decide⟩

end Law.Acts.DR_55_1980.P007
