import Law.Common

/-!
# Decreto-Lei 72/2008 (regime jurídico do contrato de seguro), batch 001

## Articles formalized
Decreto (transitional rules): art. 3 (contratos renováveis), art. 4 (contratos não sujeitos a renovação).
Anexo (RJCS): arts. 14, 15-A (the decidable parts), 17, 23, 25, 26, 27, 30, 33, 34, 35, 39, 40, 41, 55, 60, 82, 84,
88, 93, 100, 104.

## Modelling choices and readings
* Dates are `Law.Date`; "N dias a contar de t" / "no prazo de N dias" is read as "up to and including `t + N`"
  (`Date.addDays t N`), and "decorridos N dias" as "strictly after `t + N`" (`elapsedOver`). "Antecedência mínima de
  N dias" means the act is at least N days before the target date. "Três meses" uses `addMonths`, clamped to the last
  day of the target month. Day counts given as naturals follow the same convention (`≤ N` in time, `N <` elapsed).
* The date of entry into force of the decreto-lei (art. 3, art. 4) is not stated in the articles of this batch; it is
  an input (`entry`).
* Premium proration (`proRata`) is exact integer division in cents, rounding toward zero; the statute does not
  say how to round.
* Facts the text leaves to judgment (whether a omission "afectou razoavelmente a decisão de contratar", "razões
  ponderosas", "motivo justificado", relevance of an aggravation) are `Bool` inputs.
* Art. 17 n.º 2: the exceptions (dolo, elapsed deadline of ≥ 5 days set before the sinistro) are read as limiting
  only ratification made after the sinistro; the deadline is read as elapsed when the days since it was set reach it.
* Art. 25 n.º 3: the insurer is not obliged to cover a sinistro occurring before knowledge or up to the end of the
  three months; afterwards, whether the contract was annulled follows the general regime of anulabilidade (not modelled).
* Art. 25 n.º 4 and 5 can both apply (dolo of the tomador with intent to gain, and fault of the insurer). N.º 5 is
  read as prevailing (it says the premium "é devido até ao termo do contrato" without reservation). The overlap
  is shown by `art25_premium_overlap`.
* Art. 26 n.º 4: reductions apply only to a sinistro "influenced" by the omitted fact; otherwise the article is
  silent and the result is `none` (not decided).
* Art. 27 n.º 3: the "data da celebração" is read as the day on which the silence period ends.
* Art. 34: when the policy is late, n.º 3 and n.º 4 are read as cumulative restrictions on what the insurer may invoke.
* Art. 15-A: only the eligibility (n.º 3, n.º 4), the two-year update of the grelha (n.º 8), the fallback to
  decreto-lei (n.º 12), the supervisors (n.º 13), the signed information sheet (n.º 9) and the opinions required before
  publication (n.º 11) are encoded; the rest is organisational.

## Findings
None.

## Left out
Art. 15-A n.º 1, 2, 5, 6, 7, 10, 14 (contents of the national agreement, who it binds, reports): organisational.
Art. 25 n.º 3 "regime geral da anulabilidade". Art. 84 n.º 1 ("nos termos gerais") and n.º 2 (a plain duty, covered by n.º 3 and n.º 4).
-/

namespace Law.Acts.DL_72_2008.P001

open Law

/-! ## Helpers -/

/-- Add `n` months to a date, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- "Decorridos `n` dias sobre `t`": today is strictly after `t + n` days. -/
def elapsedOver (t today : Date) (n : Nat) : Bool := decide (Date.addDays t n < today)

/-- `part / whole` of `premium`, exact integer division (rounds toward zero), in cents. -/
def proRata (premium : Cents) (part whole : Nat) : Cents :=
  premium * (part : Int) / (whole : Int)

/-! ## Decreto art. 3 -/

/-- Articles of the RJCS excluded from immediate application to renewable contracts by art. 3 n.º 1 of the
decreto-lei: 18 to 26, 27, 32 to 37, 78, 87, 88, 89, 151, 154, 158, 178, 179, 185 and 187. -/
def art3ExcludedArticles : List Nat :=
  (List.range 9).map (· + 18) ++ [27] ++ (List.range 6).map (· + 32) ++
  [78, 87, 88, 89, 151, 154, 158, 178, 179, 185, 187]

/-- Source: DL 72/2008 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Whether article `art` of the RJCS governs a periodically
renewable contract on `today`: from the first renewal after the entry into force, except the articles on formation. -/
def art3_n1_rjcsApplies (art : Nat) (firstRenewalAfterEntry today : Date) : Bool :=
  decide (firstRenewalAfterEntry ≤ today) && !(art3ExcludedArticles.contains art)

/-- Source: DL 72/2008 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Supplementary (supletivo) provisions apply to a
renewable contract made before entry into force if the insurer informed the tomador of the altered clauses at least
60 days before the renewal date. -/
def art3_n2_supletiveApplies (informedOn renewal : Date) : Bool :=
  decide (Date.addDays informedOn 60 ≤ renewal)

/-- Informing 60 days before the renewal is enough; 59 days is not. -/
theorem art3_n2_boundary :
    art3_n2_supletiveApplies ⟨2025, 1, 1⟩ ⟨2025, 3, 2⟩ = true ∧
    art3_n2_supletiveApplies ⟨2025, 1, 2⟩ ⟨2025, 3, 2⟩ = false := by decide

/-- The formation articles of the RJCS (18 to 26) never apply under art. 3 n.º 1, however late the renewal. -/
theorem art3_n1_formation_never (a : Nat) (h : 18 ≤ a ∧ a ≤ 26) (r t : Date) :
    art3_n1_rjcsApplies a r t = false := by
  have : a = 18 ∨ a = 19 ∨ a = 20 ∨ a = 21 ∨ a = 22 ∨ a = 23 ∨ a = 24 ∨ a = 25 ∨ a = 26 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [art3_n1_rjcsApplies, art3ExcludedArticles]

/-! ## Decreto art. 4 -/

/-- Which regime governs a contract not subject to renewal. -/
inductive Regime | old | rjcs
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [decreto] art. 4 n.º 1 (vigor 2009-01-01). Seguros de danos not subject to renewal: the regime
in force on the date of celebration (so the RJCS only if the contract was made on or after entry into force). -/
def art4_n1_danosRegime (celebration entry : Date) : Regime :=
  if entry ≤ celebration then .rjcs else .old

/-- Last day for adapting a seguro de pessoas to the RJCS: two years after entry into force (29 February clamped). -/
def art4AdaptationDeadline (entry : Date) : Date := addMonths entry 24

/-- Source: DL 72/2008 [decreto] art. 4 n.º 2 (vigor 2009-01-01). A seguro de pessoas not subject to renewal and made
before entry into force must be adapted within two years after entry into force. -/
def art4_n2_adaptedInTime (entry adaptedOn : Date) : Bool :=
  decide (adaptedOn ≤ art4AdaptationDeadline entry)

/-- Source: DL 72/2008 [decreto] art. 4 n.º 3 (vigor 2009-01-01). The adaptation may be made on the contract's
anniversary date, as long as it does not pass the limit of n.º 2. -/
def art4_n3_anniversaryAdaptationOk (entry anniversary : Date) : Bool :=
  art4_n2_adaptedInTime entry anniversary

/-- An anniversary after the two-year limit cannot be used; the last usable date is exactly the limit. -/
theorem art4_n3_limit :
    art4_n3_anniversaryAdaptationOk ⟨2009, 1, 1⟩ ⟨2010, 12, 31⟩ = true ∧
    art4_n3_anniversaryAdaptationOk ⟨2009, 1, 1⟩ ⟨2011, 1, 2⟩ = false := by decide

/-! ## Art. 14 -/

/-- The risk a contract covers, as classified by art. 14 n.º 1. -/
inductive Risco
  | responsabilidadeSancionatoria  -- criminal, contra-ordenacional ou disciplinar (alínea a)
  | libertadePessoal               -- rapto, sequestro e outros crimes contra a liberdade pessoal (alínea b)
  | estupefacientes                -- posse ou transporte de estupefacientes ou drogas de consumo interdito (alínea c)
  | morteDeIncapaz                 -- morte de crianças < 14 anos ou de incapazes de governar a sua pessoa (alínea d)
  | outro
  deriving DecidableEq, Repr

/-- Features of a cover relevant to art. 14. -/
structure Cobertura where
  risco : Risco
  /-- n.º 2: the cover is only for the civil liability possibly associated with the sanctionable liability. -/
  soResponsabilidadeCivilAssociada : Bool := false
  /-- n.º 3: the cover only pays strictly indemnity benefits. -/
  soPrestacoesIndemnizatorias : Bool := false
  /-- n.º 4: the insured is a child under 14. -/
  criancaMenor14 : Bool := false
  /-- n.º 4: the risk covered is death by accident. -/
  morteAcidental : Bool := false
  /-- n.º 4: the policy is taken out by a school, sports or similar institution. -/
  contratadoPorInstituicao : Bool := false
  /-- n.º 4: that institution is itself a beneficiary. -/
  instituicaoBeneficiaria : Bool := false

/-- Source: DL 72/2008 [anexo] art. 14 n.º 1 a) (vigor 1900-01-01). Prohibition of covering criminal,
contra-ordenacional or disciplinary liability. -/
def art14_n1_a (c : Cobertura) : Bool := c.risco == .responsabilidadeSancionatoria

/-- Source: DL 72/2008 [anexo] art. 14 n.º 1 b) c) d) (vigor 1900-01-01). Prohibition of covering kidnapping and other
crimes against personal freedom, possession or transport of banned drugs, and the death of children under 14 or of those
unable to govern themselves. -/
def art14_n1_bcd (c : Cobertura) : Bool :=
  c.risco == .libertadePessoal || c.risco == .estupefacientes || c.risco == .morteDeIncapaz

/-- Source: DL 72/2008 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The prohibition of alínea a) does not extend to
the associated civil liability. -/
def art14_n2_exempt (c : Cobertura) : Bool := art14_n1_a c && c.soResponsabilidadeCivilAssociada

/-- Source: DL 72/2008 [anexo] art. 14 n.º 3 (vigor 1900-01-01). The prohibition of alíneas b) and d) does not cover
payment of strictly indemnity benefits. -/
def art14_n3_exempt (c : Cobertura) : Bool :=
  (c.risco == .libertadePessoal || c.risco == .morteDeIncapaz) && c.soPrestacoesIndemnizatorias

/-- Source: DL 72/2008 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Death by accident of a child under 14 is not
prohibited when contracted by a school, sports or similar institution that is not a beneficiary. -/
def art14_n4_exempt (c : Cobertura) : Bool :=
  c.risco == .morteDeIncapaz && c.criancaMenor14 && c.morteAcidental && c.contratadoPorInstituicao &&
    !c.instituicaoBeneficiaria

/-- Source: DL 72/2008 [anexo] art. 14 n.º 1 a) b) c) d) n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). A cover is prohibited
by art. 14 (leaving aside the general rules on lawfulness) iff it falls in n.º 1 and in no exception. -/
def art14_prohibited (c : Cobertura) : Bool :=
  (art14_n1_a c || art14_n1_bcd c) && !art14_n2_exempt c && !art14_n3_exempt c && !art14_n4_exempt c

/-- Drugs are never rescued by any exception: the prohibition of n.º 1 c) is unconditional. -/
theorem art14_drugs_always_prohibited (c : Cobertura) (h : c.risco = .estupefacientes) :
    art14_prohibited c = true := by
  simp [art14_prohibited, art14_n1_a, art14_n1_bcd, art14_n2_exempt, art14_n3_exempt, art14_n4_exempt, h]

/-- Criminal-liability cover is prohibited even when only strictly indemnity (n.º 3 is limited to b) and d)),
unless it is only the associated civil liability. -/
theorem art14_criminal_indemnity_still_prohibited (c : Cobertura) (h : c.risco = .responsabilidadeSancionatoria)
    (h2 : c.soResponsabilidadeCivilAssociada = false) : art14_prohibited c = true := by
  simp [art14_prohibited, art14_n1_a, art14_n1_bcd, art14_n2_exempt, art14_n3_exempt, art14_n4_exempt, h, h2]

/-- The n.º 4 exception requires a child under 14: an incapaz adult's accidental-death cover contracted by an
institution is still prohibited unless strictly indemnity (n.º 3). -/
theorem art14_n4_not_for_adult_incapaz (c : Cobertura) (h : c.risco = .morteDeIncapaz)
    (h1 : c.criancaMenor14 = false) (h2 : c.soPrestacoesIndemnizatorias = false) :
    art14_prohibited c = true := by
  simp [art14_prohibited, art14_n1_a, art14_n1_bcd, art14_n2_exempt, art14_n3_exempt, art14_n4_exempt, h, h1, h2]

/-! ## Art. 15-A -/

/-- Source: DL 72/2008 [anexo] art. 15-A n.º 3 n.º 4 (vigor 2026-04-16). A person who overcame or mitigated an
aggravated health risk or a disability has the right, as consumer, to the national agreement when taking out housing
or consumer credit (and mandatory or optional insurance tied to it), except beneficiaries of the subsidised housing
credit for disabled persons under Lei 64/2014. -/
def art15A_n3_n4_entitled (superouOuMitigou consumidor creditOrTiedInsurance bonificadoLei64_2014 : Bool) : Bool :=
  superouOuMitigou && consumidor && creditOrTiedInsurance && !bonificadoLei64_2014

/-- Source: DL 72/2008 [anexo] art. 15-A n.º 8 (vigor 2026-04-16). The reference grid must be updated every two
years: it is overdue once more than two years have passed since the last update. -/
def art15A_n8_gridOverdue (lastUpdate today : Date) : Bool :=
  decide (addMonths lastUpdate 24 < today)

/-- Source: DL 72/2008 [anexo] art. 15-A n.º 9 (vigor 2026-04-16). An applicant for credit or insurance must have been
informed of the right to be forgotten and of the agreement, in the standard information sheet, and signed that they
took notice. -/
def art15A_n9_applicationRegular (informedInSheet signedAcknowledgement : Bool) : Bool :=
  informedInSheet && signedAcknowledgement

/-- Source: DL 72/2008 [anexo] art. 15-A n.º 11 (vigor 2026-04-16). The agreement is validly in place only if it had the
preliminary opinions of the CNPD and of the DGS and was published in the Diário da República and on the signatories'
websites. -/
def art15A_n11_agreementPublishable (parecerCNPD parecerDGS publishedDR publishedSites : Bool) : Bool :=
  parecerCNPD && parecerDGS && publishedDR && publishedSites

/-- Source: DL 72/2008 [anexo] art. 15-A n.º 12 (vigor 2026-04-16). The matters of the agreement are to be set by
decreto-lei if there was no agreement by 30 June 2024, or if the agreement was renounced, terminated, not extended or not
renewed. -/
def art15A_n12_decreeLawNeeded (agreementDate : Option Date) (endedOrNotRenewed : Bool) : Bool :=
  (match agreementDate with
   | none => true
   | some d => decide ((⟨2024, 6, 30⟩ : Date) < d)) || endedOrNotRenewed

/-- Supervisor of the agreement (or of the decreto-lei): Banco de Portugal for credit contracts, ASF for insurance
contracts. -/
inductive Supervisor | bancoDePortugal | asf
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 15-A n.º 13 (vigor 2026-04-16). Compliance is supervised by the Banco de Portugal for
credit contracts and by the ASF for insurance contracts. -/
def art15A_n13_supervisor (isCredit : Bool) : Supervisor := if isCredit then .bancoDePortugal else .asf

/-- An agreement concluded exactly on 30 June 2024 avoids the decreto-lei; one day later does not. -/
theorem art15A_n12_cutoff :
    art15A_n12_decreeLawNeeded (some ⟨2024, 6, 30⟩) false = false ∧
    art15A_n12_decreeLawNeeded (some ⟨2024, 7, 1⟩) false = true := by decide

/-! ## Art. 17 -/

/-- Source: DL 72/2008 [anexo] art. 17 n.º 1 (vigor 1900-01-01). When the contract is made by a representative of the
tomador, the knowledge of the representative is opposable to the tomador as well as his own. -/
def art17_n1_knowledgeOpposable (viaRepresentative tomadorKnew representativeKnew : Bool) : Bool :=
  tomadorKnew || (viaRepresentative && representativeKnew)

/-- Ratification facts for a contract made by a representative without powers. -/
structure Ratificacao where
  sinistroOccurred : Bool
  /-- Dolo of tomador, representative, insured or beneficiary. -/
  dolo : Bool
  /-- Number of days of the deadline for ratification set by the insurer before the sinistro, if any. -/
  prazoFixadoDias : Option Nat
  /-- Days elapsed since that deadline began. -/
  diasDecorridos : Nat

/-- Source: DL 72/2008 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The contract can be ratified even after the sinistro,
except with dolo, or when a deadline of at least five days, set by the insurer before the sinistro, has already
elapsed. -/
def art17_n2_canRatify (r : Ratificacao) : Bool :=
  !r.sinistroOccurred ||
  (!r.dolo && (match r.prazoFixadoDias with
               | none => true
               | some p => decide (p < 5) || decide (r.diasDecorridos < p)))

/-- Source: DL 72/2008 [anexo] art. 17 n.º 3 (vigor 1900-01-01). When the insurer did not know of the lack of powers,
the representative owes the premium pro rata temporis until the insurer receives or learns of the refusal to ratify. -/
def art17_n3_representativePremium (insurerUnaware : Bool) (premium : Cents) (daysUntilRefusalKnown periodDays : Nat) :
    Cents :=
  if insurerUnaware then proRata premium daysUntilRefusalKnown periodDays else 0

/-- A deadline set shorter than five days does not bar ratification after the sinistro. -/
theorem art17_n2_short_deadline_irrelevant (d e : Nat) (h : d < 5) :
    art17_n2_canRatify ⟨true, false, some d, e⟩ = true := by
  simp [art17_n2_canRatify, h]

/-- With dolo, ratification after the sinistro is never possible. -/
theorem art17_n2_dolo_blocks (p : Option Nat) (e : Nat) : art17_n2_canRatify ⟨true, true, p, e⟩ = false := by
  simp [art17_n2_canRatify]

/-- The representative's premium never exceeds the premium when the elapsed days do not exceed the period. -/
theorem art17_n3_premium_bounded (premium : Cents) (a b : Nat) (hp : 0 ≤ premium) (hab : a ≤ b) (hb : 0 < b) :
    proRata premium a b ≤ premium := by
  unfold proRata
  have h1 : premium * (a : Int) ≤ premium * (b : Int) := Int.mul_le_mul_of_nonneg_left (by exact_mod_cast hab) hp
  have hb' : (0 : Int) < b := by exact_mod_cast hb
  calc premium * (a : Int) / b ≤ premium * (b : Int) / b := Int.ediv_le_ediv hb' h1
    _ = premium := Int.mul_ediv_cancel premium (Int.ne_of_gt hb')

/-! ## Art. 23 -/

/-- A breach of the information duties (or a policy not conforming to the information given). -/
structure InfoBreach where
  /-- The insurer's failure did not reasonably affect the counterparty's decision to contract. -/
  notAffectedDecision : Bool
  /-- A third-party cover was activated. -/
  thirdPartyCoverActivated : Bool
  /-- Days since the tomador received the policy. -/
  daysSincePolicy : Nat

/-- Source: DL 72/2008 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Breach of the duties of information and clarification
makes the insurer liable in damages under the general rules (true for every breach). -/
def art23_n1_insurerLiable (_ : InfoBreach) : Bool := true

/-- Source: DL 72/2008 [anexo] art. 23 n.º 2 n.º 4 (vigor 1900-01-01). The tomador may rescind, unless the failure did
not reasonably affect the decision to contract or a third-party cover was activated. N.º 4 extends this to policy
conditions not conforming to the information given before contracting. -/
def art23_n2_rightToRescind (b : InfoBreach) : Bool := !b.notAffectedDecision && !b.thirdPartyCoverActivated

/-- Source: DL 72/2008 [anexo] art. 23 n.º 3 (vigor 1900-01-01). The right to rescind must be exercised within 30 days of
receiving the policy. -/
def art23_n3_inTime (b : InfoBreach) : Bool := decide (b.daysSincePolicy ≤ 30)

/-- Source: DL 72/2008 [anexo] art. 23 n.º 3 (vigor 1900-01-01). The rescission is retroactive and the whole premium paid
is refunded. -/
def art23_n3_refund (premiumPaid : Cents) : Cents := premiumPaid

/-- Rescission is available iff the n.º 2 conditions hold and it is exercised in time. -/
def art23_canRescindNow (b : InfoBreach) : Bool := art23_n2_rightToRescind b && art23_n3_inTime b

/-- On day 30 the right can still be exercised, on day 31 not. -/
theorem art23_boundary :
    art23_canRescindNow ⟨false, false, 30⟩ = true ∧ art23_canRescindNow ⟨false, false, 31⟩ = false := by decide

/-! ## Art. 25 -/

/-- Source: DL 72/2008 [anexo] art. 25 n.º 1 n.º 2 (vigor 1900-01-01). With deliberate breach of the duty of art. 24 n.º 1
the insurer may annul by declaration sent to the tomador; if there was no sinistro, within three months of knowing the
breach. -/
def art25_annulmentInTime (sinistroOccurred : Bool) (knowledge sent : Date) : Bool :=
  sinistroOccurred || decide (sent ≤ addMonths knowledge 3)

/-- Source: DL 72/2008 [anexo] art. 25 n.º 3 (vigor 1900-01-01). The insurer is not obliged to cover a sinistro occurring
before it knew of the deliberate breach, or during the three-month period. -/
def art25_n3_insurerExcused (dolo : Bool) (sinistro knowledge : Date) : Bool :=
  dolo && decide (sinistro ≤ addMonths knowledge 3)

/-- The extent to which the insurer keeps the premium. -/
inductive PremiumUntil
  | noRightBeyondRefund   -- n.º 4 exception: insurer had dolo or gross negligence
  | endOfPeriod           -- n.º 4: end of the three-month period
  | endOfContract         -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 25 n.º 4 n.º 5 (vigor 1900-01-01). Premium due: to the end of the n.º 2 period, unless
the insurer or its representative had dolo or gross negligence (n.º 4); until the end of the contract if the tomador or
insured acted with dolo to obtain an advantage (n.º 5, read as prevailing). -/
def art25_premium (dolo insurerFault tomadorAdvantage : Bool) : Option PremiumUntil :=
  if !dolo then none
  else if tomadorAdvantage then some .endOfContract
  else if insurerFault then some .noRightBeyondRefund
  else some .endOfPeriod

/-- The overlap of n.º 4 (exception) and n.º 5: when both insurer fault and tomador's dolo for advantage occur, the
text of n.º 4 and n.º 5 point in different directions; under the reading adopted n.º 5 prevails. -/
theorem art25_premium_overlap :
    art25_premium true true true = some .endOfContract ∧ art25_premium true true false = some .noRightBeyondRefund := by
  decide

/-! ## Art. 26 -/

/-- What the insurer chose to do about a negligent omission. -/
inductive NegligentChoice
  | propose (acceptanceDays : Nat)
  | terminate
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 26 n.º 1 (vigor 1900-01-01). The insurer, by declaration sent within three months of
knowing, may propose an alteration (acceptance deadline of at least 14 days) or terminate, proving it would in no case
contract to cover risks related to the fact. -/
def art26_n1_validChoice (c : NegligentChoice) (knowledge sent : Date) (provesNeverContracts : Bool) : Bool :=
  decide (sent ≤ addMonths knowledge 3) &&
  (match c with
   | .propose d => decide (14 ≤ d)
   | .terminate => provesNeverContracts)

/-- Source: DL 72/2008 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The contract ceases 30 days after the termination
declaration is sent, or 20 days after the tomador receives the proposal if he does not reply or rejects it. -/
def art26_n2_ceasesOn (c : NegligentChoice) (sent receivedByTomador : Date) (tomadorAccepted : Bool) : Option Date :=
  match c with
  | .terminate => some (Date.addDays sent 30)
  | .propose _ => if tomadorAccepted then none else some (Date.addDays receivedByTomador 20)

/-- Source: DL 72/2008 [anexo] art. 26 n.º 3 (vigor 1900-01-01). On cessation the premium is refunded pro rata
temporis, according to the cover that existed. -/
def art26_n3_refund (premiumPaid : Cents) (daysCovered periodDays : Nat) : Cents :=
  premiumPaid - proRata premiumPaid daysCovered periodDays

/-- Outcome of a sinistro before cessation or alteration. -/
structure SinistroOutcome where
  payout : Cents
  premiumRefund : Cents
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 26 n.º 4 (vigor 1900-01-01). For a sinistro influenced by the omitted fact before
cessation or alteration: the insurer pays in proportion of the premium paid to the premium that would have been due
(a), or, proving it would never have contracted, pays nothing and only refunds the premium (b). `none`: the sinistro was
not influenced, so n.º 4 does not apply. -/
def art26_n4_outcome (influenced : Bool) (claim premiumPaid premiumDue : Cents) (provesNeverContracts : Bool) :
    Option SinistroOutcome :=
  if !influenced then none
  else if provesNeverContracts then some ⟨0, premiumPaid⟩
  else some ⟨claim * premiumPaid / premiumDue, 0⟩

/-- Proportional cover never exceeds the claim when the premium paid does not exceed the premium that was due. -/
theorem art26_n4_proportional_le (claim paid due : Cents) (hc : 0 ≤ claim) (hd : 0 < due)
    (h : paid ≤ due) : claim * paid / due ≤ claim := by
  have h1 : claim * paid ≤ claim * due := Int.mul_le_mul_of_nonneg_left h hc
  calc claim * paid / due ≤ claim * due / due := Int.ediv_le_ediv hd h1
    _ = claim := Int.mul_ediv_cancel claim (Int.ne_of_gt hd)

/-- When the premium paid is the premium that would have been due the omission costs the tomador nothing
(proportional cover is full cover). -/
theorem art26_n4_full_if_equal (claim due : Cents) (hd : 0 < due) : claim * due / due = claim :=
  Int.mul_ediv_cancel claim (Int.ne_of_gt hd)

/-! ## Art. 27 -/

/-- Facts for the deemed conclusion by silence. -/
structure SilenceFacts where
  individualContract : Bool
  tomadorIsNaturalPerson : Bool
  /-- n.º 1: proposal on the insurer's form, duly filled, with the documents required, delivered at the place indicated. -/
  insurerFormComplete : Bool
  /-- n.º 2: proposal made otherwise but authorised by the insurer, who indicated the information and documents
  needed, and the tomador followed the instructions. -/
  authorisedOtherForm : Bool
  followedInstructions : Bool
  /-- n.º 4: the insurer shows it never contracts with the characteristics of the proposal. -/
  provesNeverContracts : Bool

/-- Source: DL 72/2008 [anexo] art. 27 n.º 1 n.º 2 n.º 4 (vigor 1900-01-01). An individual contract with a natural-person
tomador is deemed concluded as proposed if the insurer is silent for 14 days from receiving a complete proposal (n.º 1) or
one made as the insurer authorised (n.º 2), unless the insurer proves it never contracts on such terms (n.º 4). -/
def art27_concludedBySilence (f : SilenceFacts) (receipt today : Date) : Bool :=
  f.individualContract && f.tomadorIsNaturalPerson &&
  (f.insurerFormComplete || (f.authorisedOtherForm && f.followedInstructions)) &&
  !f.provesNeverContracts && elapsedOver receipt today 14

/-- Source: DL 72/2008 [anexo] art. 27 n.º 3 (vigor 1900-01-01). A contract concluded by silence is governed by the
insurer's contractual conditions and tariff in force on the date of celebration, read as the first day after the 14 days
(the day the silence period ends). -/
def art27_n3_celebrationDate (receipt : Date) : Date := Date.addDays receipt 15

/-- A complete proposal does not conclude the contract on day 14 but does on day 15. -/
theorem art27_boundary :
    let f : SilenceFacts := ⟨true, true, true, false, false, false⟩
    art27_concludedBySilence f ⟨2025, 1, 1⟩ ⟨2025, 1, 15⟩ = false ∧
    art27_concludedBySilence f ⟨2025, 1, 1⟩ ⟨2025, 1, 16⟩ = true := by decide

/-! ## Art. 30 -/

/-- Source: DL 72/2008 [anexo] art. 30 n.º 2 (vigor 1900-01-01). A contract made by a mediator without specific powers is
deemed ratified if, once it knows of the contract and its content, the insurer does not oppose to the good-faith tomador
within five days of that knowledge. `oppositionDay` is the day of opposition counted from knowledge. -/
def art30_n2_deemedRatified (oppositionDay : Option Nat) (daysSinceKnowledge : Nat) : Bool :=
  match oppositionDay with
  | some d => decide (5 < d) && decide (5 < daysSinceKnowledge)
  | none => decide (5 < daysSinceKnowledge)

/-- Source: DL 72/2008 [anexo] art. 30 n.º 3 (vigor 1900-01-01). The contract is effective against the insurer, even if
not ratified, when there were weighty reasons, objectively assessed, justifying the good-faith tomador's trust in the
mediator's authority, to which the insurer also contributed. -/
def art30_n3_effectiveByAppearance (tomadorGoodFaith weightyReasons insurerContributed : Bool) : Bool :=
  tomadorGoodFaith && weightyReasons && insurerContributed

/-- Source: DL 72/2008 [anexo] art. 30 n.º 1 (vigor 1900-01-01). A contract made by a mediator without specific powers is
ineffective against the insurer unless ratified (n.º 2) or effective by appearance (n.º 3). -/
def art30_n1_effectiveAgainstInsurer (expressRatified : Bool) (oppositionDay : Option Nat) (daysSinceKnowledge : Nat)
    (goodFaith weighty contributed : Bool) : Bool :=
  expressRatified || art30_n2_deemedRatified oppositionDay daysSinceKnowledge ||
  art30_n3_effectiveByAppearance goodFaith weighty contributed

/-- An opposition on the fifth day prevents ratification; on the sixth it is late. -/
theorem art30_n2_boundary :
    art30_n2_deemedRatified (some 5) 10 = false ∧ art30_n2_deemedRatified (some 6) 10 = true := by decide

/-! ## Art. 33 -/

/-- Source: DL 72/2008 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Advertising messages cease to be integrated when a year
has passed between the end of their broadcasting and the contract, or when the message fixes a validity period and the
contract was made outside it. -/
def art33_n2_messageStillBinds (endOfMessage : Date) (validity : Option (Date × Date)) (celebration : Date) : Bool :=
  !decide (addMonths endOfMessage 12 ≤ celebration) &&
  (match validity with
   | none => true
   | some (a, b) => decide (a ≤ celebration) && decide (celebration ≤ b))

/-- Source: DL 72/2008 [anexo] art. 33 n.º 1 (vigor 1900-01-01). The contract includes the concrete and objective
advertising messages; clauses contradicting them are excluded, unless more favourable to the tomador or beneficiary.
Result: whether the clause is excluded. -/
def art33_n1_clauseExcluded (concreteAndObjective messageStillBinds contradicts moreFavourable : Bool) : Bool :=
  concreteAndObjective && messageStillBinds && contradicts && !moreFavourable

/-- A message ended exactly a year before the contract no longer binds; one day short, it still does. -/
theorem art33_n2_year_boundary :
    art33_n2_messageStillBinds ⟨2024, 1, 10⟩ none ⟨2025, 1, 10⟩ = false ∧
    art33_n2_messageStillBinds ⟨2024, 1, 10⟩ none ⟨2025, 1, 9⟩ = true := by decide

/-! ## Art. 34 -/

/-- Kind of risk for the policy-delivery deadline. -/
inductive RiskKind | massa | grandes
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The policy is delivered on celebration or sent within 14
days for mass risks, unless there is justified reason; for large risks, within the agreed period. `none` means no
deadline is fixed by the article (justified reason, or no period agreed). -/
def art34_n1_deadline (k : RiskKind) (celebration : Date) (justifiedReason : Bool) (agreedDays : Option Nat) :
    Option Date :=
  match k with
  | .massa => if justifiedReason then none else some (Date.addDays celebration 14)
  | .grandes => agreedDays.map (Date.addDays celebration)

/-- Policy delivery state. -/
structure PolicyDelivery where
  deliveredOn : Option Date
  deadline : Option Date

/-- The policy is late: not delivered by the deadline, or delivered after it. -/
def PolicyDelivery.late (p : PolicyDelivery) (today : Date) : Bool :=
  match p.deadline, p.deliveredOn with
  | some dl, some d => decide (dl < d)
  | some dl, none => decide (dl < today)
  | none, _ => false

/-- Source: DL 72/2008 [anexo] art. 34 n.º 3 n.º 4 (vigor 1900-01-01). Whether the insurer can invoke a clause. Once the
policy is delivered, clauses not in it are not opposable (n.º 3, unless the regime of negotiation error applies); if the
policy is late, clauses are opposable only if in a document signed by the tomador or previously delivered to him (n.º 4). -/
def art34_clauseOpposable (p : PolicyDelivery) (today : Date) (inPolicy negotiationError inSignedOrPriorDoc : Bool) : Bool :=
  (p.deliveredOn.isNone || inPolicy || negotiationError) &&
  (!p.late today || inSignedOrPriorDoc)

/-- Source: DL 72/2008 [anexo] art. 34 n.º 6 (vigor 1900-01-01). After the n.º 1 deadline, while the policy is undelivered,
the tomador may rescind, retroactively, with refund of the whole premium. -/
def art34_n6_canRescind (p : PolicyDelivery) (today : Date) : Bool :=
  p.deliveredOn.isNone && (match p.deadline with | some dl => decide (dl < today) | none => false)

/-- Source: DL 72/2008 [anexo] art. 34 n.º 6 (vigor 1900-01-01). Refund on rescission for non-delivery: the whole premium. -/
def art34_n6_refund (premiumPaid : Cents) : Cents := premiumPaid

/-- Source: DL 72/2008 [anexo] art. 34 n.º 5 (vigor 1900-01-01). The tomador may demand the policy at any time, even after
the contract has ended (so the right never lapses by time). -/
def art34_n5_mayDemandPolicy (_contractEnded : Bool) (_today : Date) : Bool := true

/-- A mass-risk policy sent on day 14 is in time; on day 15 it is late. -/
theorem art34_n1_boundary :
    let dl := art34_n1_deadline .massa ⟨2025, 1, 1⟩ false none
    (PolicyDelivery.late ⟨some ⟨2025, 1, 15⟩, dl⟩ ⟨2025, 2, 1⟩ = false) ∧
    (PolicyDelivery.late ⟨some ⟨2025, 1, 16⟩, dl⟩ ⟨2025, 2, 1⟩ = true) := by decide

/-! ## Art. 35 -/

/-- Source: DL 72/2008 [anexo] art. 35 (vigor 1900-01-01). After 30 days from delivery of the policy without the tomador
invoking any non-conformity, only divergences resulting from a written or other durable document can be invoked. -/
def art35_canInvoke (daysSinceDelivery : Nat) (divergenceFromDurableDocument : Bool) : Bool :=
  decide (daysSinceDelivery ≤ 30) || divergenceFromDurableDocument

/-- On day 30 any divergence can be invoked; on day 31 only documented ones. -/
theorem art35_boundary :
    art35_canInvoke 30 false = true ∧ art35_canInvoke 31 false = false ∧ art35_canInvoke 31 true = true := by decide

/-! ## Arts. 39, 40, 41 -/

/-- Source: DL 72/2008 [anexo] art. 39 (vigor 1900-01-01). Unless otherwise agreed, the contract takes effect at 0 h of the day
after celebration (the date returned is the first day of effect). -/
def art39_effectFrom (celebration : Date) (agreed : Option Date) : Date :=
  agreed.getD (Date.addDays celebration 1)

/-- Source: DL 72/2008 [anexo] art. 40 (vigor 1900-01-01). Duration in months; one year (12 months) absent stipulation. -/
def art40_durationMonths (stipulated : Option Nat) : Nat := stipulated.getD 12

/-- Source: DL 72/2008 [anexo] art. 41 n.º 1 n.º 2 (vigor 1900-01-01). Absent contrary agreement (`some b` : the parties
agreed it renews or not), a contract with initial period of exactly one year renews successively for one-year periods,
and one with a shorter or longer period does not renew. -/
def art41_renews (initialMonths : Nat) (agreed : Option Bool) : Bool :=
  agreed.getD (decide (initialMonths = 12))

/-- Source: DL 72/2008 [anexo] art. 41 n.º 3 (vigor 1900-01-01). A contract that is renewed is a single contract: the number
of contracts after `k` renewals is 1 (and 1 when not renewed). -/
def art41_n3_contractCount (_renewals : Nat) : Nat := 1

/-- A contract without stipulated duration lasts one year (art. 40) and, absent agreement, renews (art. 41 n.º 1): the
default contract is a renewable annual one. -/
theorem art40_default_renews : art41_renews (art40_durationMonths none) none = true := by decide

/-- A two-year contract does not renew absent agreement. -/
theorem art41_longer_not_renewed : art41_renews 24 none = false := by decide

/-! ## Art. 55 -/

/-- Source: DL 72/2008 [anexo] art. 55 n.º 1 (vigor 1900-01-01). The insurer cannot refuse the premium paid by a third party,
interested or not, under the law or the contract. -/
def art55_n1_insurerMayRefuse (_interested : Bool) : Bool := false

/-- Source: DL 72/2008 [anexo] art. 55 n.º 2 (vigor 1900-01-01). If the contract so provides, an interested third party
holding rights reserved in the contract may pay an overdue premium within 30 days after the due date. -/
def art55_n2_mayPayLate (contractProvides interested holdsReservedRights : Bool) (daysAfterDue : Nat) : Bool :=
  contractProvides && interested && holdsReservedRights && decide (daysAfterDue ≤ 30)

/-- Source: DL 72/2008 [anexo] art. 55 n.º 3 n.º 4 (vigor 1900-01-01). A late payment under n.º 2 reinstates the contract; the
contract may provide that it covers the risk between due date and payment, but the insurer does not cover a sinistro in
that interval which the beneficiary knew of. -/
def art55_coversGap (contractCoversGap beneficiaryKnewOfSinistro : Bool) : Bool :=
  contractCoversGap && !beneficiaryKnewOfSinistro

/-- Late payment by a third party on day 30 is allowed, on day 31 not. -/
theorem art55_n2_boundary :
    art55_n2_mayPayLate true true true 30 = true ∧ art55_n2_mayPayLate true true true 31 = false := by decide

/-! ## Art. 60 -/

/-- Source: DL 72/2008 [anexo] art. 60 n.º 1 (vigor 1900-01-01). The insurer must warn the tomador in writing of the amount,
form and place of payment at least 30 days before the premium (or instalment) falls due. -/
def art60_n1_noticeInTime (sent dueDate : Date) : Bool := decide (Date.addDays sent 30 ≤ dueDate)

/-- Source: DL 72/2008 [anexo] art. 60 n.º 2 (vigor 1900-01-01). The notice must state, legibly, the consequences of
non-payment. -/
def art60_n2_contentOk (legibleConsequences : Bool) : Bool := legibleConsequences

/-- Source: DL 72/2008 [anexo] art. 60 n.º 3 (vigor 1900-01-01). The insurer may opt not to send the notice when instalments are
at most three months apart, the contractual documents give the due dates, values and consequences, and the insurer
proves their issue, acceptance and dispatch. -/
def art60_n3_mayOmitNotice (instalmentMonths : Nat) (documentsIndicate insurerProves : Bool) : Bool :=
  decide (instalmentMonths ≤ 3) && documentsIndicate && insurerProves

/-- Source: DL 72/2008 [anexo] art. 60 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). The payment notice requirement is satisfied
by a timely, written notice with legible consequences, or by the n.º 3 exemption. -/
def art60_satisfied (sent dueDate : Date) (written legible : Bool) (instalmentMonths : Nat)
    (documentsIndicate insurerProves : Bool) : Bool :=
  (written && art60_n1_noticeInTime sent dueDate && art60_n2_contentOk legible) ||
  art60_n3_mayOmitNotice instalmentMonths documentsIndicate insurerProves

/-- Annual and semester instalments never qualify for the omission of the notice. -/
theorem art60_n3_not_for_long_instalments (m : Nat) (h : 3 < m) (a b : Bool) :
    art60_n3_mayOmitNotice m a b = false := by
  simp [art60_n3_mayOmitNotice]; omega

/-! ## Art. 82 -/

/-- Source: DL 72/2008 [anexo] art. 82 n.º 1 n.º 2 (vigor 1900-01-01). After being told of alterations to a group contract,
an insured may denounce his adhesion, unless adhesion is mandatory because of his relationship with the tomador; the
denunciation affects only him. -/
def art82_n1_mayDenounce (alterationCommunicated mandatoryByRelationship : Bool) : Bool :=
  alterationCommunicated && !mandatoryByRelationship

/-- Source: DL 72/2008 [anexo] art. 82 n.º 3 (vigor 1900-01-01). The denunciation is a written declaration sent at least 30
days in advance, to the tomador or, if the contract says so, to the insurer. -/
def art82_n3_valid (written : Bool) (sent effectDate : Date) : Bool :=
  written && decide (Date.addDays sent 30 ≤ effectDate)

/-- Recipient of the denunciation. -/
inductive Recipient | tomador | segurador
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 82 n.º 3 (vigor 1900-01-01). The recipient: the tomador, or the insurer when the
contract so determines. -/
def art82_n3_recipient (contractSaysInsurer : Bool) : Recipient := if contractSaysInsurer then .segurador else .tomador

/-! ## Art. 84 -/

/-- How the tomador ends the contract. -/
inductive Cessacao | revogacao | denuncia | resolucao
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 84 n.º 3 (vigor 1900-01-01). The notice period that the tomador owes the insured: 30 days
for revocation or denunciation; none is fixed for rescission. -/
def art84_n3_requiredNoticeDays : Cessacao → Option Nat
  | .revogacao => some 30
  | .denuncia => some 30
  | .resolucao => none

/-- Source: DL 72/2008 [anexo] art. 84 n.º 4 (vigor 1900-01-01). When the notice period is not respected for a reason
attributable to the tomador, he answers for the damages caused. -/
def art84_n4_tomadorLiable (k : Cessacao) (noticeDays : Nat) (attributableToTomador : Bool) : Bool :=
  attributableToTomador && (match art84_n3_requiredNoticeDays k with
                            | some n => decide (noticeDays < n)
                            | none => false)

/-- Rescission never gives rise to the n.º 4 liability for short notice, since no period is fixed. -/
theorem art84_resolucao_no_period (n : Nat) (b : Bool) : art84_n4_tomadorLiable .resolucao n b = false := by
  simp [art84_n4_tomadorLiable, art84_n3_requiredNoticeDays]

/-! ## Art. 88 -/

/-- Source: DL 72/2008 [anexo] art. 88 n.º 1 (vigor 1900-01-01). Adhesion to a contributory group insurance by a natural
person is deemed made as proposed if, 30 days after the proposal reaches the tomador (who must also be an insurance
mediator with powers of representation), the insurer has not notified refusal or the need for essential information.
`notificationDay` is the day, counted from receipt, of that notification. -/
def art88_n1_deemedAdhered (insuredNaturalPerson tomadorIsMediatorWithPowers : Bool) (notificationDay : Option Nat)
    (daysSinceReceipt : Nat) : Bool :=
  insuredNaturalPerson && tomadorIsMediatorWithPowers && decide (30 < daysSinceReceipt) &&
  (match notificationDay with
   | none => true
   | some d => decide (30 < d))

/-- Source: DL 72/2008 [anexo] art. 88 n.º 2 (vigor 1900-01-01). Where essential information was requested, adhesion is
likewise deemed made if the insurer does not notify refusal within 30 days after the information is supplied (directly or
through the tomador). `refusalDay` counts from the supply of the information. -/
def art88_n2_deemedAdheredAfterInfo (insuredNaturalPerson tomadorIsMediatorWithPowers : Bool) (refusalDay : Option Nat)
    (daysSinceInfo : Nat) : Bool :=
  insuredNaturalPerson && tomadorIsMediatorWithPowers && decide (30 < daysSinceInfo) &&
  (match refusalDay with
   | none => true
   | some d => decide (30 < d))

/-- Source: DL 72/2008 [anexo] art. 88 n.º 3 (vigor 1900-01-01). The insurer or tomador must give the proponent a copy of
the proposal or of the documents with essential information, endorsed with the date of receipt. -/
def art88_n3_copyOk (copyGiven dateEndorsed : Bool) : Bool := copyGiven && dateEndorsed

/-- Source: DL 72/2008 [anexo] art. 88 n.º 4 (vigor 1900-01-01). The tomador of a contributory group contract answers to the
insurer for damages from failure to hand over, or late handing over, of the proposal or documents. -/
def art88_n4_tomadorLiable (notHandedOver lateHandover : Bool) : Bool := notHandedOver || lateHandover

/-! ## Art. 93 -/

/-- Source: DL 72/2008 [anexo] art. 93 n.º 1 (vigor 1900-01-01). The tomador or insured must, within 14 days of knowing,
tell the insurer of circumstances aggravating the risk that, if known at celebration, could have influenced the decision to
contract or its terms. Result: whether the duty is breached by lateness or omission. -/
def art93_n1_dutyBreached (aggravates couldHaveInfluenced : Bool) (communicatedAfterDays : Option Nat) : Bool :=
  aggravates && couldHaveInfluenced &&
  (match communicatedAfterDays with
   | none => true
   | some d => decide (14 < d))

/-- The insurer's reaction to an aggravation. -/
inductive AggravationReaction
  | proposeModification
  | rescind (provesNeverContracts : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 72/2008 [anexo] art. 93 n.º 2 (vigor 1900-01-01). Within 30 days of knowing of the aggravation the insurer may
propose a modification, or rescind proving that it never contracts risks with the resulting characteristics. -/
def art93_n2_reactionValid (r : AggravationReaction) (daysSinceKnowledge : Nat) : Bool :=
  decide (daysSinceKnowledge ≤ 30) &&
  (match r with
   | .proposeModification => true
   | .rescind proves => proves)

/-- Source: DL 72/2008 [anexo] art. 93 n.º 2 a) (vigor 1900-01-01). The tomador must accept or refuse the proposal within the
same period (30 days); once it ends without reply, the modification is deemed approved. -/
def art93_n2_a_deemedApproved (daysSinceProposal : Nat) (replied : Bool) : Bool :=
  !replied && decide (30 < daysSinceProposal)

/-- An insurer's reaction on day 30 is in time; on day 31 it is not. -/
theorem art93_n2_boundary :
    art93_n2_reactionValid .proposeModification 30 = true ∧ art93_n2_reactionValid .proposeModification 31 = false := by
  decide

/-- Rescission requires the proof that the insurer would never contract. -/
theorem art93_n2_rescind_needs_proof (d : Nat) : art93_n2_reactionValid (.rescind false) d = false := by
  simp [art93_n2_reactionValid]

/-! ## Art. 100 -/

/-- Source: DL 72/2008 [anexo] art. 100 n.º 1 (vigor 1900-01-01). The sinistro must be reported to the insurer within the period
fixed in the contract or, absent one, in the eight days following the day the person had knowledge. -/
def art100_n1_deadline (knowledge : Date) (contractDays : Option Nat) : Date :=
  Date.addDays knowledge (contractDays.getD 8)

/-- Source: DL 72/2008 [anexo] art. 100 n.º 1 (vigor 1900-01-01). Whether the report was made in time. -/
def art100_n1_inTime (knowledge reported : Date) (contractDays : Option Nat) : Bool :=
  decide (reported ≤ art100_n1_deadline knowledge contractDays)

/-- Source: DL 72/2008 [anexo] art. 100 n.º 2 n.º 3 (vigor 1900-01-01). The report must state the circumstances, probable causes
and consequences, and the person must give all relevant information the insurer requests about the sinistro. -/
def art100_n2_n3_reportComplete (circumstances causes consequences requestedInfoGiven : Bool) : Bool :=
  circumstances && causes && consequences && requestedInfoGiven

/-- The default period of eight days is exactly overridden by the contractual period. -/
theorem art100_contract_period_overrides (k : Date) (n : Nat) : art100_n1_deadline k (some n) = Date.addDays k n := rfl

/-! ## Art. 104 -/

/-- Source: DL 72/2008 [anexo] art. 104 (vigor 1900-01-01). The insurer's obligation falls due once 30 days have elapsed from the
establishment of the facts of art. 102 (due from the day after the thirtieth). -/
def art104_due (established today : Date) : Bool := elapsedOver established today 30

/-- Due on day 31 after the establishment, not on day 30. -/
theorem art104_boundary :
    art104_due ⟨2025, 1, 1⟩ ⟨2025, 1, 31⟩ = false ∧ art104_due ⟨2025, 1, 1⟩ ⟨2025, 2, 1⟩ = true := by decide

end Law.Acts.DL_72_2008.P001
