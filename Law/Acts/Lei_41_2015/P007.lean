import Law.Common
import Law.Prazos.Counting

/-!
# Lei 41/2015 (regime jurídico da atividade da construção), batch 007

Articles 7, 9, 10, 11, 12, 14, 15, 18, 25, 26, 28, 30, 33, 36, 37, 38, 44, 50, 53, 55.

## Articles formalized
* 7 / 25: the cumulative entry requirements of the certificates of empreiteiro de obras públicas / particulares, and
  their scope (works up to 20 % of the class-1 limit; art. 7 also needs a subcategory of annex II).
* 9: commercial good standing: the two mandatory exclusions (n.ºs 1, 2), the discretionary ones (n.ºs 3-6) with
  their relevance windows (n.º 7 two years, n.º 8 five years, n.º 9 rehabilitation) and the 30-day substitution
  period of n.º 5 b).
* 10: technicians count only for the company that uses them (n.º 3), incompatibility (n.º 4), 20-day communication.
* 11: equity requirement for classes above 2 (10 % of the limit of the largest class; 20 % of the previous limit for
  the top class) and the alternative guarantee/insurance (n.º 3).
* 12: the procedure deadlines (10-day notice, correction period ≥ 15 days, 20-day decision, 5-day notification,
  tacit approval, 10-day guia), the efficacy condition of n.º 8 and the aggravated fee of n.º 10.
* 14: requests vs mere communications, cancellation causes, the heirs' authorization (n.º 6) and 15-day contraditório.
* 15: immediate alteration/cancellation and the nine-month insolvency carve-out.
* 18: 15-day communication duty and its dispensation by known protocols.
* 26: written-form threshold (10 % of class 1), nullity not invocable by the contractor, 10-year archive.
* 28: requirements of free provision of services and the authority's 10-day / 5-day periods, immediate habilitation.
* 30: monthly (day 15) and half-yearly (31 July / 31 January) statistical lists for works above 20 % of class 1.
* 33: warning before proceedings (coima frame max ≤ 5 000 €, curable, no harm, no warning/sanction in two years).
* 36: interim measures and their one-year lapse.
* 37: coima frames by gravity and person, negligence halving, classification of the art. 18 duties.
* 38: accessory sanctions only for very serious / serious infractions, two-year maximum, 10-day communication.
* 44: distribution of coima proceeds (60/30/10 and 60/20/10/10).
* 50: publication periods.
* 53 / 55: transitional regime (120-day request window) and entry into force 30 days after publication.

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Class limits come from the portaria of art. 6 n.º 2 and are
  parameters (`lim1` = class-1 limit; `lim : Nat → Cents` for others).
* Counting: art. 52, «Na contagem de todos os prazos fixados na presente lei aplicam-se as normas do
  Código do Procedimento Administrativo» (DL 4/2015 [anexo] art. 87). Periods in days are counted on
  day numbers (`Date.toDays`) with `Law.Prazos.cpaEnd`, for any calendar `C`: the day of the event
  is left out, Saturdays, Sundays and holidays do not count, and an end on a day the service is
  closed moves to the next working day. The dates of art. 30 n.º 2 for sending the lists move in the
  same way.
* The «dilação» of CPA art. 88 (5, 15 or 30 days before the period begins, for an interested party
  outside mainland Portugal) is left out. It may count in 28 n.º 4 a), where the provider is not
  established in Portugal; CPA art. 88 n.º 5 excludes it for acts done by electronic means.
* Art. 9 n.º 5 b): replacing a representative is not an act before a service, so its 30 days are
  counted in the same days but the end does not move.
* Periods in months and years end on the corresponding date (`addMonths`). None of them is a
  deadline for an act before a service (they are durations and time limits on the relevance of a
  fact), so their end does not move. That the CPA, silent on this point, leaves the end to the rule
  of art. 279 c) of the Código Civil is a reading; counting 365 days to the year is the alternative.
  A fact of «há menos de» N years stops counting on the anniversary; a period that must have run
  («decurso», «decorrido») is over on the day after it.
* Art. 55: the 30 days before the entry into force are read as consecutive days from the publication
  on 2015-06-03 (date in the DB header), because art. 52 is not yet in force while they run. The
  alternative is to count them too by the CPA, since art. 52 speaks of «todos os prazos».
* Judgment facts (irregularity "sanável", "fortes indícios", technical and financial means, owner's acceptance) are
  `Bool` inputs. Art. 9 n.ºs 3-6 are "podem": they yield a permission (`mayDeclareNotIdoneo`), not an outcome.
* Art. 37 n.º 5 (tentativa "especialmente atenuada") refers to the general regime, not read: not computed.
* Art. 33 "coima não superior a 5 000 €" is read as the maximum of the abstract frame, after negligence halving.

## Findings
* `art18_access_duty_unsanctioned`, `art37_sanctions_impic_duty`: art. 37 n.º 3 b) makes "a violação ... do n.º 2 do
  artigo 18.º" a serious infraction, but art. 18 n.º 2 is a duty of the IMPIC (to conclude protocols), which no
  construction company can breach: the reference is wrong. Art. 22 n.º 8, art. 27 and art. 28 n.º 9
  repeat "n.º 2 do artigo 18.º". The company duty of art. 18 n.º 5 (giving the IMPIC access to
  premises, sites and documents) is not cited in art. 37 n.ºs 2-4. Whether breaching it carries a
  coima depends on the reading: it does if n.º 3 b) is read as n.º 5, presumably the number meant,
  and not if b) is limited to the number written.

## Notes (not findings)
* `advertencia_only_natural_persons`: no frame for a legal person has a maximum ≤ 5 000 €, even halved for
  negligence, so art. 33 only ever benefits natural persons.
* Art. 36 n.º 1 cites "alíneas a) e b) do n.º 1 do artigo seguinte", which are coima frames (very serious, serious),
  not lists of infractions; read as "very serious or serious infractions".
* Art. 37 n.º 4 e) sanctions "alínea a) do n.º 4 do artigo 28.º", which is a duty of the licensing authority; read as
  the provider's failure to present the declaration within the 10 days. Left as a note.
* Art. 11 n.º 3 requires cover ≥ "valor limite da classe"; for the top class (no upper limit) the text gives no value.
* `art44_shares_total`: both distributions sum to 100 %.

## Left out
Art. 10 n.ºs 1-2 (annexes I and III not in this batch), art. 12 n.º 1 and 9 (form of filing / issue),
art. 18 n.ºs 2-3 (IMPIC protocols), art. 26 n.º 1 a)-e) contents, art. 28 n.ºs 2-3, 7-8, 10-11 (formal/remissive),
art. 30 n.º 1 (communication duty without deadline), art. 36 n.º 4 and art. 53 n.º 1 (judgment of "mais favorável").
-/

namespace Law.Acts.Lei_41_2015.P007

open Law Law.Prazos

/-- Without tolerância de ponto, the end by the CPA is always a counted day and never moves. -/
theorem cpaEnd_sem_tolerancia (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (t k : Nat) (hk : 0 < k) : cpaEnd C false t k = addC C.biz t k := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  exact cpa_transfer_idle C ht ha t j

/-! ## Articles 7 and 25: certificates -/

/-- Source: Lei 41/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Cumulative requirements of the certificate of
empreiteiro de obras públicas: good standing, technical capacity, work-accident insurance. -/
def certPublicasEligible (idoneo capTecnica seguroAT : Bool) : Bool :=
  idoneo && capTecnica && seguroAT

/-- Source: Lei 41/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Works covered by the public-works certificate:
value ≤ 20 % of the class-1 limit and within a subcategory of annex II. -/
def certPublicasCovers (lim1 value : Cents) (annexII : Bool) : Bool :=
  decide (value * 100 ≤ lim1 * 20) && annexII

/-- Source: Lei 41/2015 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Cumulative requirements of the certificate of
empreiteiro de obras particulares: good standing and work-accident insurance (no technical capacity, n.º 3). -/
def certParticularesEligible (idoneo seguroAT : Bool) : Bool :=
  idoneo && seguroAT

/-- Source: Lei 41/2015 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Private works covered by the private-works
certificate: value ≤ 20 % of the class-1 limit. Also the private-works scope of the public-works certificate
(art. 7 n.º 3). -/
def certParticularesCovers (lim1 value : Cents) : Bool :=
  decide (value * 100 ≤ lim1 * 20)

/-- Source: Lei 41/2015 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Certificates have no expiry date: validity
depends only on not being cancelled or suspended (also art. 25 n.º 4). -/
def certValid (cancelled suspended : Bool) : Bool := !cancelled && !suspended

/-- Anyone eligible for the public-works certificate is eligible for the private-works one. -/
theorem publicas_implies_particulares (i t s : Bool) :
    certPublicasEligible i t s = true → certParticularesEligible i s = true := by
  cases i <;> cases t <;> cases s <;> decide

/-! ## Article 9: idoneidade comercial -/

/-- Facts relevant to commercial good standing. -/
structure IdoneidadeFacts where
  insolvent : Bool
  insolvencyPlan : Bool          -- plano de insolvência decretado judicialmente
  prohibitionInForce : Bool      -- proibição do exercício do comércio / da construção em vigor
  /-- number of definitive convictions for wilful very serious infractions of this law, aggregated per n.º 4 -/
  dolosoMuitoGraveCount : Nat
  /-- day of full compliance with the last sanction (n.º 7); `none` while there is none -/
  lastSanctionCompliance : Option Date
  /-- effective prison for an n.º 6 crime, in the criminal record -/
  prisonForListedCrime : Bool
  /-- day on which the criminal conviction became final (n.º 8) -/
  criminalFinal : Date
  rehabilitated : Bool           -- n.º 9

/-- Source: Lei 41/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Mandatory lack of good standing: insolvency
without a court-approved plan, or (n.º 2) a prohibition still in force. -/
def notIdoneoMandatory (f : IdoneidadeFacts) : Bool :=
  (f.insolvent && !f.insolvencyPlan) || f.prohibitionInForce

/-- Source: Lei 41/2015 [decreto] art. 9 n.º 7, art. 52 (vigor 1900-01-01). The n.º 3 convictions
no longer count «após o decurso do prazo de dois anos» from full compliance with the last
sanction. -/
def convictionsRelevant (f : IdoneidadeFacts) (today : Date) : Bool :=
  f.lastSanctionCompliance.all fun d => decide (today ≤ addMonths d 24)

/-- Source: Lei 41/2015 [decreto] art. 9 n.º 8, art. 52 (vigor 1900-01-01). Criminal convictions
count only if already final, «há menos de cinco anos», and (n.º 9) the person was not
rehabilitated. -/
def criminalRelevant (f : IdoneidadeFacts) (today : Date) : Bool :=
  f.prisonForListedCrime && decide (f.criminalFinal ≤ today) &&
    decide (today < addMonths f.criminalFinal 60) && !f.rehabilitated

/-- Source: Lei 41/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The IMPIC may (n.ºs 3, 5, 6) declare lack of
good standing: three wilful very serious convictions still relevant, or a relevant criminal conviction; it must
then give reasons (n.º 10). -/
def mayDeclareNotIdoneo (f : IdoneidadeFacts) (today : Date) : Bool :=
  notIdoneoMandatory f || (decide (3 ≤ f.dolosoMuitoGraveCount) && convictionsRelevant f today) ||
    criminalRelevant f today

/-- Source: Lei 41/2015 [decreto] art. 9 n.º 5 b), art. 52 (vigor 1900-01-01). A legal person whose
legal representative is not idóneo keeps good standing only if it replaces that person within 30
days, in the days of the CPA, of knowing the fact.

One that had already replaced that person keeps it: n.º 5 b) is for those that «não procedam à
respetiva substituição». -/
def legalPersonLosesStanding (C : Cal) (repNotIdoneo : Bool) (known : Nat)
    (replaced : Option Nat) : Bool :=
  repNotIdoneo && !replaced.any fun d => decide (d ≤ addC C.biz known 30)

/-- The discretionary power always covers the mandatory cases. -/
theorem mandatory_within_power (f : IdoneidadeFacts) (today : Date) :
    notIdoneoMandatory f = true → mayDeclareNotIdoneo f today = true := by
  intro h; simp [mayDeclareNotIdoneo, h]

/-- An insolvency with a court-approved plan does not by itself exclude good standing. -/
theorem plan_saves (f : IdoneidadeFacts) (hp : f.insolvencyPlan = true) (hn : f.prohibitionInForce = false) :
    notIdoneoMandatory f = false := by
  simp [notIdoneoMandatory, hp, hn]

/-! ## Article 10: capacidade técnica -/

/-- Source: Lei 41/2015 [decreto] art. 10 n.º 3 (vigor 1900-01-01). A technician counts towards a company's minimum
only for the one company that uses him for that purpose, and (n.º 4) only if not in an incompatible public
function, unless authorized. -/
def technicianCounts (designatedCompany company : Nat) (incompatible authorized : Bool) : Bool :=
  decide (designatedCompany = company) && (!incompatible || authorized)

/-- Source: Lei 41/2015 [decreto] art. 10 n.º 5, art. 52 (vigor 1900-01-01). Last day to communicate
cessation or incompatibility of a technician: 20 days after the fact (both company and
technician). -/
def technicianCommunicationDeadline (C : Cal) (factDay : Nat) : Nat := cpaEnd C false factDay 20

theorem technician_counts_once (d c₁ c₂ : Nat) (i a : Bool)
    (h₁ : technicianCounts d c₁ i a = true) (h₂ : technicianCounts d c₂ i a = true) : c₁ = c₂ := by
  simp [technicianCounts] at h₁ h₂; omega

/-! ## Article 11: capacidade económica e financeira -/

/-- Source: Lei 41/2015 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Minimum equity for a company whose largest
intended class is `k`, with `top` the highest class of the portaria and `lim` the class limits: none up to class 2;
10 % of the limit of class `k`; for the top class, 20 % of the limit of the previous class. Returned ×100. -/
def minEquityX100 (lim : Nat → Cents) (top k : Nat) : Cents :=
  if k ≤ 2 then 0 else if k = top then lim (k - 1) * 20 else lim k * 10

/-- Source: Lei 41/2015 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Financial capacity is shown by equity, or
alternatively by a guarantee / civil-liability insurance with capital ≥ the limit of the class. -/
def financialCapacityOk (lim : Nat → Cents) (top k : Nat) (equity cover : Cents) : Bool :=
  decide (minEquityX100 lim top k ≤ equity * 100) || (decide (2 < k) && decide (lim k ≤ cover))

/-- Cliff between classes 2 and 3: nothing is required at class 2, a tenth of the class-3 limit at class 3. -/
theorem equity_cliff (lim : Nat → Cents) (top : Nat) (ht : top ≠ 3) :
    minEquityX100 lim top 2 = 0 ∧ minEquityX100 lim top 3 = lim 3 * 10 := by
  simp [minEquityX100]; omega

/-- The top class needs exactly twice what the previous class needs (20 % vs 10 % of the same limit). -/
theorem equity_top_doubles (lim : Nat → Cents) (top : Nat) (h : 3 < top) :
    minEquityX100 lim top top = 2 * minEquityX100 lim top (top - 1) := by
  unfold minEquityX100
  have h1 : ¬ top ≤ 2 := by omega
  have h2 : ¬ top - 1 ≤ 2 := by omega
  have h3 : top - 1 ≠ top := by omega
  simp only [h1, h2, h3, if_false, if_true]
  generalize lim (top - 1) = x
  rw [Int.mul_comm 2, Int.mul_assoc]
  rfl

/-! ## Article 12: procedure -/

/-- Inputs of an entry request, as day numbers. -/
structure Pedido where
  presented : Nat
  /-- `some (notifiedDay, grantedPeriod, deliveredDay?)` when corrections were requested (n.º 2 / n.º 3) -/
  correction : Option (Nat × Nat × Option Nat)
  decisionDay : Option Nat

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 2, art. 52 (vigor 1900-01-01). The correction request
is lawful when notified within 10 days of the presentation, not before it, and grants at least 15
days. -/
def correctionLawful (C : Cal) (p : Pedido) : Bool :=
  match p.correction with
  | none => true
  | some (n, period, _) =>
    decide (p.presented ≤ n) && decide (n ≤ cpaEnd C false p.presented 10) && decide (15 ≤ period)

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 4, art. 52 (vigor 1900-01-01). Start of the 20-day
decision period: receipt of the request, receipt of the requested elements, or the end of the period
granted if they were not delivered. -/
def decisionStart (C : Cal) (p : Pedido) : Nat :=
  match p.correction with
  | none => p.presented
  | some (_, _, some d) => d
  | some (n, period, none) => cpaEnd C false n period

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 4, art. 52 (vigor 1900-01-01). Last day for the final
decision. -/
def decisionDeadline (C : Cal) (p : Pedido) : Nat := cpaEnd C false (decisionStart C p) 20

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 6, art. 52 (vigor 1900-01-01). Tacit approval when no
final decision has been taken within the n.º 4 period, once that period is over. -/
def tacitlyApproved (C : Cal) (p : Pedido) : Bool :=
  match p.decisionDay with
  | none => true
  | some d => decide (decisionDeadline C p < d)

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 5, art. 52 (vigor 1900-01-01). Last day to notify the
final decision. -/
def notificationDeadline (C : Cal) (decision : Nat) : Nat := cpaEnd C false decision 5

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 7, art. 52 (vigor 1900-01-01). Last day to issue the
payment guia after the decision or the tacit approval. -/
def guiaDeadline (C : Cal) (decisionOrTacit : Nat) : Nat := cpaEnd C false decisionOrTacit 10

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 8 (vigor 1900-01-01). The approval takes effect only if the fee is paid
within the period of the guia and any coimas due are paid. -/
def approvalEffective (approved feePaidInTime coimasPaid : Bool) : Bool :=
  approved && feePaidInTime && coimasPaid

/-- Source: Lei 41/2015 [decreto] art. 12 n.º 10, art. 52 (vigor 1900-01-01). After extinction for
non-payment, a new request made «antes de decorrido um ano» from the extinction carries an
aggravated fee. -/
def aggravatedFee (extinction newRequest : Date) : Bool :=
  decide (extinction ≤ newRequest) && decide (newRequest ≤ addMonths extinction 12)

/-- If the IMPIC stays silent after a correction request notified in time, and nothing is delivered,
the decision period ends at the latest `10 + period + 20` days of the CPA after the presentation,
where `period` is the correction period granted (on a calendar without tolerância de ponto). -/
theorem silent_worst_case (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (pr n period : Nat) (hn : n ≤ cpaEnd C false pr 10) (hp : 0 < period) :
    decisionDeadline C ⟨pr, some (n, period, none), none⟩ ≤
      cpaEnd C false pr (10 + period + 20) := by
  have e := cpaEnd_sem_tolerancia C ht ha
  rw [e _ _ (by omega)] at hn
  simp only [decisionDeadline, decisionStart]
  rw [e _ _ (by omega), e _ _ hp, e _ _ (by omega), addC_add, addC_add]
  exact addC_mono_s _ (addC_mono_s _ hn _) _

/-! ## Article 14: alteração e cancelamento -/

/-- Source: Lei 41/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Raising a class or adding (sub)categories needs
a request under art. 12 (n.º 3: proof of technical and financial capacity); lowering or cancelling is a mere
communication with immediate effect (n.º 2). -/
inductive Alteracao | elevar | inscrever | diminuir | cancelarCategoria
  deriving DecidableEq, Repr

/-- Source: Lei 41/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Whether the change needs a request (true) or a
mere communication with immediate effect (false, n.º 2). -/
def needsRequest : Alteracao → Bool
  | .elevar | .inscrever => true
  | .diminuir | .cancelarCategoria => false

/-- Source: Lei 41/2015 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Causes of cancellation relating to the holder. -/
inductive CausaCancelamento | vontade | extincaoPC | falecimentoInterdicao | liquidacaoInsolvencia
  deriving DecidableEq, Repr

/-- Source: Lei 41/2015 [decreto] art. 14 n.º 6 (vigor 1900-01-01). After death/interdiction/incapacity, heirs,
guardian or curator may obtain a provisional title (n.º 7) to finish works in progress if they prove technical and
financial means and the owner accepts. -/
def provisionalTitle (c : CausaCancelamento) (worksInProgress means ownerAccepts : Bool) : Bool :=
  decide (c = .falecimentoInterdicao) && worksInProgress && means && ownerAccepts

/-- Source: Lei 41/2015 [decreto] art. 14 n.º 8, art. 52 (vigor 1900-01-01). Last day of the prior
hearing of the holder: 15 days after notification of the intended change or cancellation. -/
def contraditorioDeadline (C : Cal) (notified : Nat) : Nat := cpaEnd C false notified 15

/-! ## Article 15: controlo oficioso -/

/-- Source: Lei 41/2015 [decreto] art. 15 n.º 3 (vigor 1900-01-01). The IMPIC must immediately alter or cancel a title
whose requirements are no longer met, except (n.º 4) for companies declared insolvent less than nine months ago,
whose titles stay in force, save cancellation for liquidation under art. 14 n.º 5 d). -/
def mustAlterOrCancel (requirementsFail insolvent : Bool) (monthsSinceInsolvency : Nat) (liquidation : Bool) : Bool :=
  liquidation || (requirementsFail && !(insolvent && decide (monthsSinceInsolvency < 9)))

theorem insolvency_carveout_ends (m : Nat) (h : 9 ≤ m) :
    mustAlterOrCancel true true m false = true := by
  simp [mustAlterOrCancel, Nat.not_lt.mpr h]

/-! ## Article 18: duties towards the IMPIC -/

/-- Source: Lei 41/2015 [decreto] art. 18 n.º 1, art. 52 (vigor 1900-01-01). Last day to communicate
an occurrence: 15 days after it is verified; the duty is dispensed (n.º 4) once the company knows of
a protocol covering it (`none`). -/
def art18Deadline (C : Cal) (occurrence : Nat) (protocolKnown : Bool) : Option Nat :=
  if protocolKnown then none else some (cpaEnd C false occurrence 15)

/-- Paragraphs / alíneas of art. 18 that state duties. -/
inductive Art18 | n1a | n1b | n1c | n1d | n1e | n1f | n1g | n2 | n5
  deriving DecidableEq, Repr

inductive Addressee | company | impic
  deriving DecidableEq, Repr

/-- Source: Lei 41/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Who is bound by each duty: n.º 1 and n.º 5 bind
construction companies; n.º 2 binds the IMPIC. -/
def art18Addressee : Art18 → Addressee
  | .n2 => .impic
  | _ => .company

inductive Gravidade | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- Source: Lei 41/2015 [decreto] art. 37 n.º 3 b) (vigor 1900-01-01). Gravity attached to each art. 18 duty:
n.º 1 a), e), f) and n.º 2 serious; n.º 1 b), c), d), g) light (n.º 4 b)); n.º 5 not listed. -/
def art18Gravity : Art18 → Option Gravidade
  | .n1a | .n1e | .n1f | .n2 => some .grave
  | .n1b | .n1c | .n1d | .n1g => some .leve
  | .n5 => none

/-- The companies' duty of art. 18 n.º 5 (access for inspection) is not among the numbers that
art. 37 n.ºs 2-4 cite. It has no coima only if n.º 3 b) is limited to the number written. -/
theorem art18_access_duty_unsanctioned :
    art18Addressee .n5 = .company ∧ art18Gravity .n5 = none := by decide

/-- Finding: the only art. 18 item cited in art. 37 that no company can breach is n.º 2, a duty of
the IMPIC. -/
theorem art37_sanctions_impic_duty :
    ∀ p : Art18, art18Gravity p ≠ none → art18Addressee p = .impic → p = .n2 := by
  intro p; cases p <;> decide

/-! ## Article 26: written form of private works contracts -/

/-- Source: Lei 41/2015 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Contracts of private works (and subcontracts)
above 10 % of the class-1 limit must be in writing. -/
def writtenFormRequired (lim1 value : Cents) : Bool := decide (lim1 * 10 < value * 100)

/-- Source: Lei 41/2015 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Nullity for lack of form can be invoked by
anyone except the company hired by the owner. -/
def mayInvokeNullity (lim1 value : Cents) (written isContractor : Bool) : Bool :=
  writtenFormRequired lim1 value && !written && !isContractor

/-- Source: Lei 41/2015 [decreto] art. 26 n.º 4, art. 52 (vigor 1900-01-01). Contracts are
archived for 10 years from acceptance of the works. -/
def archiveUntil (acceptance : Date) : Date := addMonths acceptance 120

/-- Private-works certificate holders work in the band (10 %, 20 %] of class 1 only under written contracts. -/
theorem written_band (lim1 v : Cents) (h1 : lim1 * 10 < v * 100) (h2 : certParticularesCovers lim1 v = true) :
    writtenFormRequired lim1 v = true ∧ v * 100 ≤ lim1 * 20 := by
  unfold Cents at *
  simp [writtenFormRequired, certParticularesCovers] at *
  exact ⟨h1, h2⟩

/-! ## Article 28: free provision of services -/

/-- Source: Lei 41/2015 [decreto] art. 28 n.º 1 (vigor 1900-01-01). An EEA provider may work occasionally in Portugal
on a private work of value `value` if: established in the EEA, of good standing, (b) either insured / guaranteed
for the value of each work above the class-2 limit or with the financial capacity of art. 11, and (c) insured for
work accidents. -/
def freeProvisionOk (lim2 value cover : Cents) (eea idoneo finCapacity seguroAT : Bool) : Bool :=
  eea && idoneo && (decide (value ≤ lim2) || decide (value ≤ cover) || finCapacity) && seguroAT

/-- Source: Lei 41/2015 [decreto] art. 28 n.º 5 (vigor 1900-01-01). A provider meeting n.º 1 may work immediately:
on works without prior control automatically (n.º 6); on works under prior control once the declaration of n.º 2
or the form of n.º 3 is submitted, even before registration. -/
def mayStartNow (meetsN1 priorControl declared : Bool) : Bool :=
  meetsN1 && (!priorControl || declared)

/-- Source: Lei 41/2015 [decreto] art. 28 n.º 4 a), art. 52 (vigor 1900-01-01). Last day for the
provider to present the missing declaration: 10 days from the authority's notice. -/
def declarationDeadline (C : Cal) (notice : Nat) : Nat := cpaEnd C false notice 10

/-- Source: Lei 41/2015 [decreto] art. 28 n.º 4 b), art. 52 (vigor 1900-01-01). Last day for the
authority to send the IMPIC the information on an unregistered provider: five days. -/
def authorityReportDeadline (C : Cal) (check : Nat) : Nat := cpaEnd C false check 5

/-! ## Article 30: statistics -/

/-- Source: Lei 41/2015 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Works reported for statistics: value above 20 %
of the class-1 limit. -/
def statisticsReportable (lim1 value : Cents) : Bool := decide (lim1 * 20 < value * 100)

/-- Source: Lei 41/2015 [decreto] art. 30 n.º 2 a), art. 52 (vigor 1900-01-01). Last day to send the
list of works of month `m` of year `y`: day 15 of the following month, or the next working day. -/
def monthlyDue (C : Cal) (y m : Nat) : Nat :=
  roll C.opn (if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩ : Date).toDays

/-- Source: Lei 41/2015 [decreto] art. 30 n.º 2 b), art. 52 (vigor 1900-01-01). Last day to send the
half-yearly list: 31 July (first half of `y`) or 31 January of `y + 1` (second half), or the next
working day. -/
def semesterDue (C : Cal) (y : Nat) (firstHalf : Bool) : Nat :=
  roll C.opn (if firstHalf then ⟨y, 7, 31⟩ else ⟨y + 1, 1, 31⟩ : Date).toDays

/-- 31 January 2027 is a Sunday: the list of the second half of 2026 may be sent on Monday. -/
theorem semestre_2026_ate_1_fevereiro : semesterDue pt 2026 false = D 2027 2 1 := by
  decide +kernel

/-- Works within a certificate's scope are never in the statistical list (art. 25 n.º 2 vs art. 30 n.º 2). -/
theorem certificate_works_not_reported (lim1 v : Cents) :
    certParticularesCovers lim1 v = true → statisticsReportable lim1 v = false := by
  unfold Cents at *
  simp [certParticularesCovers, statisticsReportable]

/-! ## Article 37: coimas -/

inductive Pessoa | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: Lei 41/2015 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents for intentional
infractions: very serious 7 500-100 000 € (natural persons 2 000-8 350,40 €); serious 1 000-3 000 € /
5 000-30 000 €; light 500-1 500 € / 3 000-20 000 € (natural / legal persons). -/
def frame : Gravidade → Pessoa → Cents × Cents
  | .muitoGrave, .singular => (200000, 835040)
  | .muitoGrave, .coletiva => (750000, 10000000)
  | .grave, .singular => (100000, 300000)
  | .grave, .coletiva => (500000, 3000000)
  | .leve, .singular => (50000, 150000)
  | .leve, .coletiva => (300000, 2000000)

/-- Source: Lei 41/2015 [decreto] art. 37 n.º 6 (vigor 1900-01-01). Negligence halves both limits (exact, in cents;
all limits are even). -/
def frameFor (g : Gravidade) (p : Pessoa) (negligent : Bool) : Cents × Cents :=
  let f := frame g p
  if negligent then (f.1 / 2, f.2 / 2) else f

def rank : Gravidade → Nat
  | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- Frames are well formed and both limits rise with gravity, for each person and each culpability. -/
theorem frames_monotone : ∀ (g h : Gravidade) (p : Pessoa) (n : Bool), rank g ≤ rank h →
    (frameFor g p n).1 ≤ (frameFor g p n).2 ∧
    (frameFor g p n).1 ≤ (frameFor h p n).1 ∧ (frameFor g p n).2 ≤ (frameFor h p n).2 := by
  intro g h p n
  cases g <;> cases h <;> cases p <;> cases n <;> decide

/-- Source: Lei 41/2015 [decreto] art. 33 n.º 1 (vigor 1900-01-01). The IMPIC must first notify the offender to
regularize when the frame maximum is ≤ 5 000 €, the irregularity is curable, there is no sign of harm to third
parties and (n.º 3) the offender was not warned or sanctioned for the same kind of infraction in the last two
years. -/
def advertenciaRequired (g : Gravidade) (p : Pessoa) (negligent sanavel harm : Bool)
    (priorSameKindLast2y : Bool) : Bool :=
  decide ((frameFor g p negligent).2 ≤ 500000) && sanavel && !harm && !priorSameKindLast2y

/-- Note: the warning regime never applies to legal persons. -/
theorem advertencia_only_natural_persons (g : Gravidade) (n s h r : Bool) :
    advertenciaRequired g .coletiva n s h r = false := by
  cases g <;> cases n <;> simp [advertenciaRequired, frameFor, frame]

/-- For natural persons it covers serious and light infractions, and very serious ones only when negligent. -/
theorem advertencia_muito_grave_singular (n : Bool) :
    advertenciaRequired .muitoGrave .singular n true false false = n := by
  cases n <;> decide

/-! ## Articles 36 and 38: interim measures and accessory sanctions -/

/-- Source: Lei 41/2015 [decreto] art. 36 n.º 3, art. 52 (vigor 1900-01-01). An interim suspension
is in force until lifted (by the IMPIC president or a court), replaced by an interdiction sanction,
or «pelo decurso do prazo de um ano» from the decision imposing it. -/
def interimInForce (imposed today : Date) (lifted interdictionApplied : Bool) : Bool :=
  !lifted && !interdictionApplied && decide (imposed ≤ today) &&
    decide (today ≤ addMonths imposed 12)

/-- Source: Lei 41/2015 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Accessory sanctions are possible only with a coima
for a very serious or serious infraction. -/
def accessoryAllowed : Gravidade → Bool
  | .muitoGrave | .grave => true
  | .leve => false

/-- Source: Lei 41/2015 [decreto] art. 38 n.º 3, art. 52 (vigor 1900-01-01). Last day of an
accessory sanction: the end fixed in it, at most two years from the definitive decision. -/
def accessoryEnd (definitive fixedEnd : Date) : Date :=
  if fixedEnd ≤ addMonths definitive 24 then fixedEnd else addMonths definitive 24

/-- Source: Lei 41/2015 [decreto] art. 38 n.º 2, art. 52 (vigor 1900-01-01). After interdiction or
suspension the company tells the IMPIC its works in progress within 10 days of the decision becoming
definitive. -/
def worksListDeadline (C : Cal) (definitive : Nat) : Nat := cpaEnd C false definitive 10

/-! ## Article 44: proceeds -/

/-- Source: Lei 41/2015 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Shares (milli-percent) for State, IMPIC, issuing
entity; n.º 2 (after tax enforcement): State, IMPIC, AT, issuing entity. -/
def art44Shares (afterEnforcement : Bool) : List Rate :=
  if afterEnforcement then [60000, 20000, 10000, 10000] else [60000, 30000, 10000]

theorem art44_shares_total (b : Bool) : (art44Shares b).foldl (· + ·) 0 = 100000 := by
  cases b <;> decide

/-! ## Article 50: publication -/

/-- Source: Lei 41/2015 [decreto] art. 50 n.º 1 g), art. 52 (vigor 1900-01-01). The list has the
titles cancelled «há menos de um ano». -/
def cancelledListed (cancelled today : Date) : Bool :=
  decide (cancelled ≤ today) && decide (today < addMonths cancelled 12)

/-- Source: Lei 41/2015 [decreto] art. 50 n.º 2, art. 52 (vigor 1900-01-01). End of publication of a
sanction: main sanctions two years from definitiveness (a); accessory sanctions and interim measures
for their duration or until lifted or revoked (b, c). -/
def publicationEnd (mainSanction : Bool) (definitive measureEnd : Date) : Date :=
  if mainSanction then addMonths definitive 24 else measureEnd

/-! ## Articles 53 and 55: transitional and entry into force -/

/-- Source: Lei 41/2015 [decreto] art. 55 (vigor 1900-01-01). Entry into force: 30 days after
publication (DR 2015-06-03), read as consecutive days (see the header). -/
def entryIntoForce : Date := Date.addDays ⟨2015, 6, 3⟩ 30

/-- Source: Lei 41/2015 [decreto] art. 53 n.º 3, art. 52 (vigor 1900-01-01). Last day to request the
raising of the subcategory classes to the empreiteiro-geral class: 120 days after entry into
force. -/
def art53RequestDeadline (C : Cal) : Nat := cpaEnd C false entryIntoForce.toDays 120

/-- Source: Lei 41/2015 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Old alvarás valid on entry into force become
alvarás de obras públicas of indefinite validity; old registration titles become public-works certificates (n.º 4). -/
inductive OldTitle | alvara | tituloRegisto
  deriving DecidableEq, Repr

/-- Source: Lei 41/2015 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Converted title (or none if not valid on entry
into force). `true` = alvará de empreiteiro de obras públicas, `false` = certificado de empreiteiro de obras públicas. -/
def convert (t : OldTitle) (validOnEntry : Bool) : Option Bool :=
  if validOnEntry then some (t = .alvara) else none

theorem entry_date : entryIntoForce = ⟨2015, 7, 3⟩ := by
  decide +kernel

/-- The request of art. 53 n.º 3 could be made at least until 18 December 2015: 120 weekdays after
the entry into force. Every holiday on a weekday moves the end further, whatever the calendar. -/
theorem art53_deadline_ge (C : Cal) : D 2015 12 18 ≤ art53RequestDeadline C := by
  have h : D 2015 12 18 = addC bizW entryIntoForce.toDays 120 := by
    decide +kernel
  have h1 := addC_sub C.biz bizW (biz_sub_bizW C) entryIntoForce.toDays 120
  simp only [art53RequestDeadline, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  exact Nat.le_trans (Nat.le_trans (Nat.le_of_eq h) h1) (roll_ge _ _)

end Law.Acts.Lei_41_2015.P007
