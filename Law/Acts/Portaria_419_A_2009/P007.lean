import Law.Common

/-!
# Portaria 419-A/2009 (Regulamento das Custas Processuais, implementing rules), batch 007

## Articles formalized
7 (conta), 11 (custas of minors), 17 (electronic payment), 20 (DUC issue),
22 (proof of payment), 23 (errors in DUC payment), 26 (taxa sancionatória excepcional), 28 (voluntary
payment of the conta), 33 (reclamação da nota justificativa), 36 (IGFIJ revenue), 38 (small amounts),
40 (payments by transfer), 41 (payment by cheque). Nothing triaged.

## Modelling choices
* Money in cents, the UC is a parameter `uc : Cents`. "superior a 10 UC" is `amount > 10 * uc`, "inferior a
  1/4 UC" is `4 * amount < uc`, "inferior a 1/10 de UC" is `10 * amount < uc` (exact, no rounding).
* Procedural periods in days are day offsets from the trigger (`Date.addDays`); the general rules on
  suspension of procedural periods are not modelled (they are outside this batch). Art. 41 n.º 5 says its
  180-day period does not suspend at all, so there `addDays` is exact.
* Art. 7 n.º 1, n.º 2 (payment order of RCP art. 34 n.º 2, not read here) and art. 22 n.º 2 / n.º 4 are clerical
  steps; art. 7 is formalized through n.º 5 (5-day deadline) and n.º 6 (who requests the conta).
* Art. 23 gives "vinte e quatro horas" without a trigger; we count it from the payment (in hours).
* Art. 26: "no prazo de 20 dias, após trânsito em julgado" could bound either the issue of the guia or the
  payment; we model it as the payment deadline counted from trânsito em julgado.
* Art. 28 n.º 2 / n.º 3 / n.º 4: the entities of RCP art. 15 a) are a Bool input; the trigger notification is
  the account notification, or (n.º 3) the notification of the new conta / final decision on the reclamação,
  or (n.º 4) the notification after the process returns to the 1st instance.
* Art. 40 n.º 2 «obrigatório sempre que o destinatário seja pessoa colectiva ou organismo público, em qualquer
  caso, quando se trate de quantias superiores a 10 UC»: read as a disjunction (legal person/public body, or
  any recipient above 10 UC). `art40_readings_differ` shows the conjunctive reading gives a different result.
* Art. 41 n.º 3 «até ao prazo de cinco anos» gives no start; we count five years from the loss of validity.

## Findings
* `art28_ab_overlap_if_any_island`, `art28_readings_differ_iff` (art. 28 n.º 1 a) and b); depends
  on the reading): a) gives 5 days to a resident «no continente ou numa das ilhas das Regiões
  Autónomas» when «naquele ou nestas correr o processo». First reading: «nestas» is any of the
  islands. Then a resident of one island whose process runs on another matches both a) and b),
  which gives 15 days when «o processo correr noutra ilha». Second reading: the process runs in the
  place of residence, on the mainland or on that island. Then the two do not overlap. In both
  readings the answer is 15 days, because b) names the exact case; `dilacao` applies that.
  `art28_readings_differ_iff` does not compare these two readings: it compares `dilacao` with a
  variant of the first in which a) prevails and gives 5 days (`dilacaoAFirst`), which b), being the
  special rule, rules out. The Código de Processo Civil (Lei 41/2013, anexo) has the same rule for
  service, in art. 245 n.º 2: «correndo a ação no continente ou em outra ilha, ou vice-versa, a
  dilação é de 15 dias».

## Notes (not findings)
* Art. 17 n.º 4 lets acts/papéis avulsos below 1/4 UC be paid in cash at court, while n.º 2 makes every payment
  by a legal person electronic; for a legal person paying a small avulso both apply (`art17_n2_n4_overlap`);
  n.º 4 is the specific rule and only permissive.
* Art. 40/41: a recipient for whom transfer is mandatory but who supplied no bank identification has no
  payment route (art. 41 n.º 1 excludes "os casos previstos no artigo anterior") until the data are supplied
  (`art40_41_no_route`); a practical requirement, not a gap.
* Art. 41 n.º 4 counts from knowledge «da morte do titular», although death is not among the grounds of n.º 3
  a) / b); harmless.
* Art. 20 limits issue to 3 DUC per person without a time window; modelled as a count of DUC already issued
  to that person on that request.

## Left out
Art. 7 n.º 2 (order of payments, by reference to RCP art. 34 n.º 2), art. 22 n.ºs 2 and 4
(indication and registration of the DUC), art. 33 n.º 4 (subsidiary application of RCP art. 31) and
the general rules on suspension of procedural periods.
-/

namespace Law.Acts.Portaria_419_A_2009.P007

open Law

/-! ## Art. 7 — Conta -/

/-- Source: Portaria 419-A/2009 [decreto] art. 7 n.º 5 (vigor 2012-03-29). Processes whose conta implies only
reversals (estornos) are entered within 5 days after the end of the period for reclamação da conta. -/
def estornoEntryDeadline (endOfReclamationPeriod : Date) : Date :=
  endOfReclamationPeriod.addDays 5

/-- Source: Portaria 419-A/2009 [decreto] art. 7 n.º 6 (vigor 2012-03-29). On deserção da instância the parties
must request the drawing-up of the conta; otherwise (n.º 1) the conta is drawn up once the process ends. -/
def contaRequiresPartyRequest (desertion : Bool) : Bool := desertion

/-- Source: Portaria 419-A/2009 [decreto] art. 7 n.º 1 n.º 6 (vigor 2012-03-29). Whether the section draws up the
conta: after the process ends and all movements are registered, unless deserção requires a party request. -/
def contaDrawnUp (processEnded movementsRegistered desertion partyRequested : Bool) : Bool :=
  if desertion then partyRequested else processEnded && movementsRegistered

/-! ## Art. 11 — Minors -/

inductive CustasDebtor | legalRepresentative | generalRules
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 11 n.º 2 (vigor 2012-03-29). If the minor subject to a measure in
a jurisdição de menores process is under 16, the legal representative is responsible for the custas; at 16 or
more the article is silent (general rules). -/
def custasDebtorMinor (age : Nat) : CustasDebtor :=
  if age < 16 then .legalRepresentative else .generalRules

/-! ## Art. 17 — Electronic means of payment -/

inductive Means | electronic | bankCounter | bankTransfer | courtCash
  deriving DecidableEq, Repr

inductive Procedure | ordinary | injunction | europeanInjunction
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 17 n.º 2 (vigor 2018-09-30). Payments above 10 UC and any payment
by a legal person must be electronic. -/
def electronicMandatory (uc amount : Cents) (legalPerson : Bool) : Bool :=
  decide (amount > 10 * uc) || legalPerson

/-- Source: Portaria 419-A/2009 [decreto] art. 17 n.º 1 n.º 2 n.º 3 n.º 4 n.º 5 n.º 6 (vigor 2018-09-30). Whether a
means of payment is allowed. `none`: injunção, governed by Portaria 220-A/2008 (n.º 5). European injunction:
bank transfer only (n.º 6). Otherwise electronic always (n.º 1); bank counter (cheque or cash) unless electronic
is mandatory and possible (n.º 1-3); cash at court for avulsos below 1/4 UC (n.º 4). -/
def meansAllowed (uc amount : Cents) (proc : Procedure) (legalPerson electronicPossible avulso : Bool)
    (m : Means) : Option Bool :=
  match proc with
  | .injunction => none
  | .europeanInjunction => some (m == .bankTransfer)
  | .ordinary =>
    some <| match m with
      | .electronic => true
      | .bankCounter => !electronicMandatory uc amount legalPerson || !electronicPossible
      | .bankTransfer => false
      | .courtCash => avulso && decide (4 * amount < uc)

/-- Art. 17 n.º 2 and n.º 4 both apply to a legal person paying an avulso below 1/4 UC: electronic is
mandatory, yet cash at court is allowed. -/
theorem art17_n2_n4_overlap (uc amount : Cents) (h : 4 * amount < uc) :
    electronicMandatory uc amount true = true ∧
    meansAllowed uc amount .ordinary true true true .courtCash = some true := by
  simp [electronicMandatory, meansAllowed, h]

/-! ## Art. 20 — DUC issue -/

/-- Source: Portaria 419-A/2009 [decreto] art. 20 (vigor 1900-01-01). Courts' sections and registries issue a DUC
on request, up to 3 DUC per person, if the person indicates the elements needed. -/
def mayIssueDUC (alreadyIssuedToPerson : Nat) (elementsIndicated : Bool) : Bool :=
  elementsIndicated && decide (alreadyIssuedToPerson < 3)

/-! ## Art. 22 — Proof of payment -/

/-- Source: Portaria 419-A/2009 [decreto] art. 22 n.º 1 (vigor 2013-09-01). Proof of payment is due together with
the pleading or request, unless a legal provision says otherwise. -/
def proofWithPleadingRequired (legalExceptionApplies : Bool) : Bool := !legalExceptionApplies

/-- Source: Portaria 419-A/2009 [decreto] art. 22 n.º 3 (vigor 2013-09-01). Outside cases ruled otherwise, a DUC
payment requires filing the proof in the process within 5 days after the payment date; `none` when another
rule applies. -/
def proofDeadline (paymentDate : Date) (otherRuleApplies : Bool) : Option Date :=
  if otherRuleApplies then none else some (paymentDate.addDays 5)

/-! ## Art. 23 — Errors in DUC payment -/

inductive DucCorrection | none | requestRefund (excess : Int) | payRemainder (remainder : Int)
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 23 (vigor 2012-03-29). After a mistake in the amount entered in the
DUC: request refund of the excess from the secretaria, or pay the remainder by a new DUC (autoliquidação). -/
def ducCorrection (due paid : Int) : DucCorrection :=
  if paid > due then .requestRefund (paid - due)
  else if paid < due then .payRemainder (due - paid) else .none

/-- Source: Portaria 419-A/2009 [decreto] art. 23 (vigor 2012-03-29). The correction must be made within 24 hours
(counted here from the payment, in hours). -/
def ducCorrectionInTime (paymentHour actionHour : Nat) : Bool :=
  decide (paymentHour ≤ actionHour ∧ actionHour ≤ paymentHour + 24)

/-- After the correction the party has paid exactly what is due. -/
theorem ducCorrection_settles (due paid : Int) :
    (match ducCorrection due paid with
     | .none => paid | .requestRefund e => paid - e | .payRemainder r => paid + r) = due := by
  unfold ducCorrection
  by_cases h1 : paid > due
  · simp only [h1, if_true]; exact Int.sub_sub_self paid due
  · by_cases h2 : paid < due
    · simp only [h1, h2, if_true, if_false]; rw [Int.add_comm, Int.sub_add_cancel]
    · simp only [h1, h2, if_false]; omega

/-! ## Art. 26 — Taxa sancionatória excepcional -/

/-- Source: Portaria 419-A/2009 [decreto] art. 26 (vigor 1900-01-01). The taxa sancionatória excepcional is paid by
guia and DUC sent to the responsible party, within 20 days after the decision fixing it becomes final. -/
def taxaSancionatoriaDeadline (transitoEmJulgado : Date) : Date := transitoEmJulgado.addDays 20

/-! ## Art. 28 — Voluntary payment of the conta -/

inductive Residence | continent | island (id : Nat) | abroad
  deriving DecidableEq, Repr

inductive Venue | continent | island (id : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 28 n.º 1 a) (vigor 2012-03-29). Literal scope of a): residence on
the continent or an island of the Autonomous Regions, and the process «naquele ou nestas» (any island). -/
def caseA : Residence → Venue → Bool
  | .continent, .continent => true
  | .island _, .island _ => true
  | _, _ => false

/-- Source: Portaria 419-A/2009 [decreto] art. 28 n.º 1 b) (vigor 2012-03-29). Scope of b): continent resident with
the process on an island, or island resident with the process on another island or the continent. -/
def caseB : Residence → Venue → Bool
  | .continent, .island _ => true
  | .island i, .island j => i != j
  | .island _, .continent => true
  | _, _ => false

/-- Source: Portaria 419-A/2009 [decreto] art. 28 n.º 1 a) b) c) (vigor 2012-03-29). Dilação added to the 10-day
period: 30 days abroad (c), 15 days in case b) (taking precedence as the specific rule), 5 days in case a). -/
def dilacao (r : Residence) (v : Venue) : Nat :=
  match r with
  | .abroad => 30
  | _ => if caseB r v then 15 else 5

/-- «Nestas» as any island, with a) winning whenever it matches: 5 days from one island to
another. It is neither of the two readings of the finding, which give 15 days. -/
def dilacaoAFirst (r : Residence) (v : Venue) : Nat :=
  match r with
  | .abroad => 30
  | _ => if caseA r v then 5 else 15

/-- Source: Portaria 419-A/2009 [decreto] art. 28 n.º 1 (vigor 2012-03-29). Voluntary payment period in days:
10 days plus the dilação. -/
def prazoVoluntario (r : Residence) (v : Venue) : Nat := 10 + dilacao r v

/-- Last day of the month `k` months after the month of `t`. -/
def lastDayOfMonthAfter (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

inductive AccountTrigger
  | notified (d : Date)               -- n.º 1: notification of the conta
  | reclaimed (d : Date)              -- n.º 3: notification of the new conta or final decision rejecting the reclamação
  | appealedArt31n6 (d : Date)        -- n.º 4: notification once the process returns to the 1st instance
  deriving DecidableEq, Repr

def AccountTrigger.date : AccountTrigger → Date
  | .notified d | .reclaimed d | .appealedArt31n6 d => d

/-- Source: Portaria 419-A/2009 [decreto] art. 28 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 2012-03-29). Last day for voluntary
payment of the conta. Public entities of RCP art. 15 a): last day of the month after the notification (n.º 2);
others: trigger + 10 days + dilação. The trigger is the notification of n.º 1, n.º 3 or n.º 4. -/
def paymentDeadline (trig : AccountTrigger) (art15aPublic : Bool) (r : Residence) (v : Venue) : Date :=
  if art15aPublic then lastDayOfMonthAfter trig.date 1
  else trig.date.addDays (prazoVoluntario r v)

/-- Finding, if «nestas» is any island (`caseA`): a resident of one island whose process runs on
another island matches both a) and b). -/
theorem art28_ab_overlap_if_any_island (i j : Nat) (h : i ≠ j) :
    caseA (.island i) (.island j) = true ∧ caseB (.island i) (.island j) = true := by
  simp [caseA, caseB, h]

/-- `dilacao` (15 days) and the variant in which a) prevails (5 days) differ exactly for a resident
of one island whose process runs on another. -/
theorem art28_readings_differ_iff (r : Residence) (v : Venue) :
    dilacao r v ≠ dilacaoAFirst r v ↔ ∃ i j, i ≠ j ∧ r = .island i ∧ v = .island j := by
  cases r <;> cases v <;> simp [dilacao, dilacaoAFirst, caseA, caseB]

/-- Every combination is covered by a), b) or c): there is no residence/venue pair without a dilação rule. -/
theorem art28_covered (r : Residence) (v : Venue) :
    r = .abroad ∨ caseA r v = true ∨ caseB r v = true := by
  cases r <;> cases v <;> simp [caseA, caseB]

/-- The non-public voluntary period is between 15 and 40 days. -/
theorem prazoVoluntario_bounds (r : Residence) (v : Venue) :
    15 ≤ prazoVoluntario r v ∧ prazoVoluntario r v ≤ 40 := by
  cases r <;> cases v <;> simp [prazoVoluntario, dilacao] <;> split <;> omega

/-! ## Art. 33 — Reclamação da nota justificativa -/

/-- Source: Portaria 419-A/2009 [decreto] art. 33 n.º 1 (vigor 2012-03-29). The reclamação is filed within 10 days
after notification to the counterparty. -/
def reclamacaoNotaDeadline (notification : Date) : Date := notification.addDays 10

/-- Source: Portaria 419-A/2009 [decreto] art. 33 n.º 1 (vigor 2012-03-29). The judge decides within an equal
period (10 days) from the reclamação. -/
def decisaoNotaDeadline (reclamacao : Date) : Date := reclamacao.addDays 10

/-- Source: Portaria 419-A/2009 [decreto] art. 33 n.º 2 (vigor 2012-03-29). The reclamação requires depositing the
whole value of the nota; it is admissible only with that deposit and within the deadline. -/
def reclamacaoNotaAdmissible (notaValue deposit : Cents) (notification filed : Date) : Bool :=
  decide (deposit ≥ notaValue) && decide (filed ≤ reclamacaoNotaDeadline notification)

/-- Source: Portaria 419-A/2009 [decreto] art. 33 n.º 3 (vigor 2012-03-29). Appeal in one degree only if the value
of the nota exceeds 50 UC. -/
def recursoNotaAdmissible (uc notaValue : Cents) : Bool := decide (notaValue > 50 * uc)

/-! ## Art. 36 — IGFIJ revenue from the judicial system -/

inductive Revenue
  | a_taxaJustica | b_actosAvulsos | c_taxaSancionatoria | d_multasProcessuais | e_naoDevolvidas
  | f_quantiasAcrescidas | g_jurosInjuncao | h_art37RCP | i_cominacoes | j_contraOrdenacoes
  | l_saldoArquivo | m_encargos | n_outras
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 36 n.º 2 (vigor 2012-03-29). Default interest on the n.º 1 amounts is
IGFIJ revenue, except for c), d) and g). -/
def interestIsIgfijRevenue : Revenue → Bool
  | .c_taxaSancionatoria | .d_multasProcessuais | .g_jurosInjuncao => false
  | _ => true

/-- Source: Portaria 419-A/2009 [decreto] art. 36 n.º 1 j) (vigor 2012-03-29). IGFIJ share of contra-ordenação amounts
collected by the courts: 10 % (exact, in units of 10⁻⁵ cent). -/
def igfijContraOrdenacaoShare (collected : Cents) : Int := scaled collected 10000

/-! ## Art. 38 — Small amounts -/

/-- Source: Portaria 419-A/2009 [decreto] art. 38 (vigor 1900-01-01). Amounts whose total and final value is below
1/10 UC are neither collected from nor refunded to the parties. -/
def belowCollectionThreshold (uc total : Cents) : Bool := decide (10 * total < uc)

/-- Below 1/10 UC is inside the art. 17 n.º 4 cash band (below 1/4 UC). -/
theorem art38_within_art17_cash_band (uc total : Cents) (ht : 0 ≤ total)
    (h : belowCollectionThreshold uc total = true) : 4 * total < uc := by
  simp [belowCollectionThreshold] at h
  unfold Cents at *
  omega

/-! ## Art. 40 and 41 — Payments by IGFIJ -/

/-- Source: Portaria 419-A/2009 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Transfer is mandatory for a legal person or
public body, and in any case above 10 UC (disjunctive reading). -/
def transferMandatory (uc amount : Cents) (legalOrPublic : Bool) : Bool :=
  legalOrPublic || decide (amount > 10 * uc)

/-- Conjunctive reading of art. 40 n.º 2 (legal person/public body AND above 10 UC). -/
def transferMandatoryConj (uc amount : Cents) (legalOrPublic : Bool) : Bool :=
  legalOrPublic && decide (amount > 10 * uc)

theorem art40_readings_differ (uc amount : Cents) (legalOrPublic : Bool) :
    transferMandatory uc amount legalOrPublic ≠ transferMandatoryConj uc amount legalOrPublic ↔
      (legalOrPublic = true ∧ amount ≤ 10 * uc) ∨ (legalOrPublic = false ∧ amount > 10 * uc) := by
  unfold transferMandatory transferMandatoryConj
  unfold Cents at *
  cases legalOrPublic <;> by_cases h : amount > 10 * uc <;> simp [h] <;> omega

inductive PayoutMethod | transfer | cheque | noRoute
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 40 n.º 1 (vigor 1900-01-01).
Source: Portaria 419-A/2009 [decreto] art. 41 n.º 1 (vigor 1900-01-01). IGFIJ payouts: transfer when NIB and NIF were supplied; otherwise, outside the art. 40
cases, cheque if the NIF was supplied; else no route until the data are supplied. -/
def payoutMethod (uc amount : Cents) (legalOrPublic nib nif : Bool) : PayoutMethod :=
  if nib && nif then .transfer
  else if transferMandatory uc amount legalOrPublic then .noRoute
  else if nif then .cheque else .noRoute

theorem art40_41_no_route (uc amount : Cents) (nif : Bool) :
    payoutMethod uc amount true false nif = .noRoute := by
  simp [payoutMethod, transferMandatory]

/-- Source: Portaria 419-A/2009 [decreto] art. 41 n.º 2 (vigor 1900-01-01). A cheque loses validity (in favour of
IGFIJ) if not presented by the last day of the 2nd month after the month of issue. -/
def chequeValidUntil (issue : Date) : Date := lastDayOfMonthAfter issue 2

def chequeStillValid (issue presented : Date) : Bool := decide (presented ≤ chequeValidUntil issue)

inductive ReplacementGround | illnessOrJustifiedAbsence | lostMailOrAddressChange
  deriving DecidableEq, Repr

/-- Source: Portaria 419-A/2009 [decreto] art. 41 n.º 3 n.º 4 n.º 5 (vigor 1900-01-01). Replacement of an expired
cheque on request: ground a) or b) (n.º 3); request within 180 calendar days of effective knowledge of the
loss of validity or of the holder's death, not suspended on weekends, holidays or judicial vacations (n.º 4-5);
and within five years (counted here from the loss of validity). -/
def replacementGranted (issue knowledge request : Date) (ground : Option ReplacementGround) : Bool :=
  let expiry := chequeValidUntil issue
  ground.isSome
    && decide (expiry < request)
    && decide (request ≤ knowledge.addDays 180)
    && decide (request ≤ ({ expiry with y := expiry.y + 5 } : Date))

example : chequeValidUntil ⟨2024, 12, 15⟩ = ⟨2025, 2, 28⟩ := by decide
example : chequeValidUntil ⟨2023, 12, 1⟩ = ⟨2024, 2, 29⟩ := by decide

end Law.Acts.Portaria_419_A_2009.P007
