import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 34/2008 and its Anexo III (Regulamento das Custas Processuais, RCP), batch 013

## Articles formalized
* Decreto art. 17: 10 % of coimas collected by the courts to the IGFEJ, the rest to the DGT.
* Anexo III arts. 4 (exemptions, with the claw-backs of n.ºs 3-7), 5 (which date fixes the UC), 6 (general rules:
  90 % reductions, variable fee paid at its minimum, the remainder above 275 000 €), 7 (special rules: appeals,
  injunctions turned into actions), 8 (criminal and contra-ordenação fees), 9 (fees for separate acts and
  certificates), 10 (taxa sancionatória excepcional), 13 (who pays; the aggravated rate for heavy litigant
  companies), 14 (when to pay, second instalment, fine, validity of the payment proof), 15 (dispensation of prior
  payment), 17 (fixed remunerations), 20 and 23 (encargos and their non-payment), 25, 26 and 26-A (custas de parte),
  27 and 28 (multas), 29 (when the conta is drawn up) and 31 (reform and complaint against the conta).

## Triaged
Decreto arts. 1 (reference-only), 20 and 22 (superseded: dated 2008/2009 one-off steps).

## Modelling choices and readings
* Money in cents (`Nat`); the UC, tables i-A to v and the transport rates are parameters (the tables are not part of
  these articles). Where the text uses ½ UC, 1/10 UC or 0,30 €, amounts are returned in tenths of a cent (`deci`).
* Days are day numbers; a term of `k` days counted from day `t` ends on day `t + k` (raw last day; procedural
  counting and transfer to the next working day are not applied). Art. 14 n.ºs 7-8 use `Law.Date` with
  `Law.Prazos.addMonths` (CC 279 c)) for the six months.
* Judgments left to the judge or the registry ("especial complexidade", "manifesta improcedência", "culpa grave",
  "insuficiência económica") are `Bool` inputs.
* Art. 26 n.º 3 a): "na proporção do vencimento" is `winnerTaxa * wonNum / wonDen` with floor division; 50 % in
  n.º 3 c) is floor division by 2. The statute does not say how to round.
* Art. 6 n.ºs 3-4: after a paper filing the party pays "o valor desta" — either the full taxa again (reading
  `full`) or the 10 % balance (reading `balance`). `art6_readings_differ`: under `full` the party pays 190 % of the
  taxa, more than if it had never claimed the reduction. The `balance` reading is the coherent one; not a finding.
* Art. 6 n.ºs 3 and 9 both reduce "a 90 % do seu valor"; whether they stack (81 %) is not said. Only the single
  reductions are encoded.
* Art. 13 n.º 3 vs n.º 7: a heavy-litigant company that is also a coligada falls under table i-C (n.º 3) and i-B
  (n.º 7); no priority is stated. Both selectors are given; `art13_heavy_coligada_conflict` shows they differ.
* Art. 23 n.º 3: "o prazo referido no número anterior" may be the 10-day term of art. 20 n.º 1 (the other party's
  window then coincides with the late-payment window of n.º 2) or the 5-day grace period (it follows it).
  Both readings are given (`OtherPartyReading`).
* Art. 29 n.º 1: the list of dispensations ends "c) ... ; e d)". Read conjunctively it can never apply: b) needs an
  insolvency process and c) an enforcement process (`art29_conjunctive_unreachable`). It is read disjunctively.
  Drafting slip, not a finding.
* Art. 4 n.º 1 l) (menores, maiores acompanhados, ausentes e incertos) and p) (incapazes, ausentes e incertos) overlap;
  redundant, harmless. Art. 13 n.º 2 cites "n.º 3 do artigo 13.º" of the table i-A/C; kept as written.
* Art. 4 n.º 1 n) (exempt below 20 UC) and art. 15 n.º 1 d) (dispensed from prior payment at 20 UC or more) split
  every civil claim in criminal proceedings exactly in two: `civilClaim_partition`.
* Art. 25 n.º 2 d) and art. 26 n.º 3 c), n.º 5: when the fees exceed the 26 c) value they need not be listed and the
  cap of n.º 5 does not apply; the "nota referida na alínea d)" is read as the nota justificativa itself.

## Findings
* `art13_exactly200_heavy_but_unlisted` (Anexo III art. 13 n.ºs 3 and 5): n.º 3 applies the
  aggravated table to a company with «200 ou mais» filings in the previous year, but the annual list
  of n.º 5, made «Para efeitos do disposto no n.º 3», names only those with «mais de 200». A company
  with exactly 200 filings owes the aggravated fee and is not on the list. The fee does not change:
  by n.º 6 the clerk checks «mediante pesquisa no sistema informático» whether n.º 3 applies. That
  n.ºs 4 and 5 leave out the «providências cautelares» of n.º 3 is not claimed: the word
  «procedimentos» can cover them (`art13_heavy_at_210_unlisted_at_150` only shows what changes if it
  does not).

## Left out
Art. 4 n.º 1 / n.º 2 grounds other than h), j), n) are enumerated as tags (their conditions are qualitative).
Art. 13 n.º 1 (subsidiary application of the CPC), art. 17 n.ºs 1-3 and 7 (who fixes, modalities, medical
examinations under another diploma), art. 20 n.º 4, art. 25 n.º 2 a)-c), e) (contents of the nota), art. 29 n.ºs 2-5
and art. 31 n.º 2, 4 (procedure). Tables i-A to v.
-/

namespace Law.Acts.DL_34_2008.P013

open Law

/-! ## Decreto art. 17 -/

/-- Source: DL 34/2008 [decreto] art. 17 n.ºs 1-2 (vigor 1900-01-01). Split of a coima collected by a court,
in tenths of a cent: 10 % to the IGFEJ, the remaining 90 % deposited with the DGT for the beneficiaries. -/
def coimaSplitDeci (collected : Nat) : Nat × Nat := (collected, 9 * collected)

/-! ## Anexo III art. 4: exemptions -/

/-- Grounds of art. 4 n.º 1 (subjective exemptions). -/
inductive Ground1 | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | u | v | x | z | aa
  deriving DecidableEq, Repr

/-- Grounds of art. 4 n.º 2 (objective exemptions; g) revoked). -/
inductive Ground2 | a | b | c | d | e | f | h
  deriving DecidableEq, Repr

inductive Ground | n1 (k : Ground1) | n2 (k : Ground2)
  deriving DecidableEq, Repr

/-- Source: DL 34/2008 [anexo3] art. 4 n.º 1 h) (vigor 2020-04-01). Workers or family members in labour matters,
represented by the MP or free union lawyers, with gross income (at filing or dismissal) not above 200 UC. -/
def workerExempt (labourMatter representedByMPOrFreeUnion : Bool) (grossIncome uc : Nat) : Bool :=
  labourMatter && representedByMPOrFreeUnion && decide (grossIncome ≤ 200 * uc)

/-- Source: DL 34/2008 [anexo3] art. 4 n.º 1 j) (vigor 2020-04-01). Detained or imprisoned defendants found by the
registry to be in economic insufficiency, provided the detention lasts until the payment would be due. -/
def prisonerExempt (detainedInPrison insufficiencyFound stillDetainedAtPayment : Bool) : Bool :=
  detainedInPrison && insufficiencyFound && stillDetainedAtPayment

/-- Source: DL 34/2008 [anexo3] art. 4 n.º 1 n) (vigor 2020-04-01). Claimant and defendant in a civil claim in
criminal proceedings are exempt when its value is below 20 UC. -/
def civilClaimExempt (claimValue uc : Nat) : Bool := decide (claimValue < 20 * uc)

/-- Facts at the end of the case that can revive liability of an exempt party (art. 4 n.ºs 3-6). -/
structure ExemptOutcome where
  /-- n.º 3: the acts were not done in the exercise of functions -/
  notInFunctions : Bool
  /-- n.º 3: the party acted with dolus or gross fault -/
  dolusOrGrossFault : Bool
  /-- n.º 4: the insolvency request was withdrawn or rejected (in limine or by judgment) -/
  insolvencyWithdrawnOrRejected : Bool
  /-- n.º 5: the claim is manifestly unfounded -/
  manifestlyUnfounded : Bool
  /-- n.º 6: the party's claim was totally defeated -/
  totallyDefeated : Bool

/-- Source: DL 34/2008 [anexo3] art. 4 n.ºs 3, 4 e 5 (vigor 2020-04-01). The exempt party pays the costs in full
(nos termos gerais) in the cases listed. -/
def exemptLiableForCosts : Ground → ExemptOutcome → Bool
  | .n1 .c, o | .n1 .d, o => o.notInFunctions || o.dolusOrGrossFault
  | .n1 .u, o => o.insolvencyWithdrawnOrRejected
  | .n1 .b, o | .n1 .f, o | .n1 .x, o | .n2 .b, o => o.manifestlyUnfounded
  | _, _ => false

/-- Grounds named in art. 4 n.º 6. -/
def n6Ground : Ground → Bool
  | .n1 .b | .n1 .f | .n1 .g | .n1 .h | .n1 .s | .n1 .t | .n1 .x | .n2 .b => true
  | _ => false

/-- Source: DL 34/2008 [anexo3] art. 4 n.º 6 (vigor 2020-04-01). Besides n.º 5, for the grounds listed the exempt
party bears, at the end, the encargos it caused when its claim is totally defeated. -/
def exemptLiableForEncargos (g : Ground) (o : ExemptOutcome) : Bool :=
  exemptLiableForCosts g o || (n6Ground g && o.totallyDefeated)

/-- Source: DL 34/2008 [anexo3] art. 4 n.º 7 (vigor 2020-04-01). The exemption does not cover reimbursing the
winner's custas de parte, except in cases of economic insufficiency under the legal-aid law. -/
def exemptPaysPartyCosts (economicInsufficiency : Bool) : Bool := !economicInsufficiency

/-! ## Anexo III art. 5: which date fixes the UC -/

inductive Charge | taxaJustica | encargo | multaOuPenalidade
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 5 n.ºs 3-4 (vigor 2026-12-01). The UC applicable to the taxa de justiça is the
one in force when the process starts (whenever the taxa is paid); for encargos, multas and penalties, the one in
force when the taxable or penalised act is done. -/
def ucReferenceDay : Charge → (processStart actDay : Nat) → Nat
  | .taxaJustica, s, _ => s
  | _, _, a => a

/-! ## Anexo III art. 6: general rules -/

/-- Source: DL 34/2008 [anexo3] art. 6 n.ºs 3 e 9 (vigor 2026-12-01). Taxa due, in tenths of a cent: 90 % when
electronic filing is optional for an unrepresented party and all pieces were filed electronically (n.º 3), or in an
administrative process whose pleadings follow the official forms (n.º 9); otherwise the full taxa. -/
def taxaAfterReductionDeci (taxa : Nat) (n3Applies n9Applies : Bool) : Nat :=
  if n3Applies || n9Applies then 9 * taxa else 10 * taxa

inductive PaperReading | full | balance
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 6 n.º 4 (vigor 2026-12-01). Total paid, in tenths of a cent, by a party who paid
90 % up front and then filed a piece on paper: under `full` it pays "o valor desta" again in full, under `balance`
only the missing 10 %. -/
def paidAfterPaperDeci (r : PaperReading) (taxa : Nat) : Nat :=
  9 * taxa + (match r with | .full => 10 * taxa | .balance => taxa)

theorem art6_readings_differ (taxa : Nat) (h : 0 < taxa) :
    paidAfterPaperDeci .balance taxa = 10 * taxa ∧ paidAfterPaperDeci .full taxa > 10 * taxa := by
  simp [paidAfterPaperDeci]; omega

/-- Source: DL 34/2008 [anexo3] art. 6 n.º 6 (vigor 2026-12-01). In a variable-fee process the taxa is first
liquidated at its minimum; the excess (if any) is paid at the end. Returns (now, at the end). -/
def variableTaxaSchedule (minimum finalTaxa : Nat) : Nat × Nat := (minimum, finalTaxa - minimum)

/-- Source: DL 34/2008 [anexo3] art. 6 n.ºs 7-8 (vigor 2026-12-01). The remainder of the taxa de justiça goes to
the final account only for causes worth more than 275 000 € (cents), unless the judge dispenses it with reasons, and
never when the process ends before the instruction phase is concluded. -/
def remainderInFinalAccount (causeValue : Nat) (judgeDispenses endedBeforeInstruction : Bool) : Bool :=
  decide (causeValue > 27500000) && !judgeDispenses && !endedBeforeInstruction

inductive Payer | impulsor | losingParty
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 14 n.º 9 (vigor 2026-12-01). Who pays the remainder of art. 6 n.º 7: the party
who gave the procedural impulse is dispensed unless condemned at the end; otherwise it goes to the losing party. -/
def remainderPayer (impulsorCondemned : Bool) : Payer :=
  if impulsorCondemned then .impulsor else .losingParty

/-! ## Anexo III art. 7: special rules -/

/-- Source: DL 34/2008 [anexo3] art. 7 n.º 2 (vigor 2026-12-01). In appeals the appellant pays with the
alegações; the respondent pays only if it files contra-alegações, with them. -/
def appealTaxaDue (isAppellant filesCounterAllegations : Bool) : Bool :=
  isAppellant || filesCounterAllegations

/-- Source: DL 34/2008 [anexo3] art. 7 n.º 6 (vigor 2026-12-01). Injunction that continues as an action: author and
defendant pay the taxa within 10 days of distribution; the author deducts what it paid for the injunction (n.º 4).
Returns (last day, amount due). -/
def injunctionAsActionDue (distributionDay taxaAction paidForInjunction : Nat) (isAuthor : Bool) : Nat × Nat :=
  (distributionDay + 10, if isAuthor then taxaAction - paidForInjunction else taxaAction)

/-- Source: DL 34/2008 [anexo3] art. 7 n.º 7 (vigor 2026-12-01). For incidents or procedures of special complexity
the judge may set a higher value at the end, within the limits of table ii (parameters). -/
def incidentTaxaAllowed (base chosen tableMax : Nat) (specialComplexity : Bool) : Bool :=
  chosen == base || (specialComplexity && decide (base < chosen ∧ chosen ≤ tableMax))

/-! ## Anexo III art. 8: criminal and contra-ordenação proceedings -/

/-- Source: DL 34/2008 [anexo3] art. 8 n.ºs 1-2 (vigor 2026-12-01). The self-assessed 1 UC for becoming assistente
or for an instruction requested by the assistente may be corrected at the end to a value from 1 UC to 10 UC. -/
def assistenteFeeInFrame (uc fee : Nat) : Bool := decide (uc ≤ fee ∧ fee ≤ 10 * uc)

/-- Source: DL 34/2008 [anexo3] art. 8 n.º 3 (vigor 2026-12-01). The payment proof must come with the request when
filed at the registry, or within 10 days when the request is made in the proceedings. -/
def assistenteProofOnTime (filedAtRegistry : Bool) (requestDay : Nat) : Option Nat → Bool
  | none => false
  | some p => if filedAtRegistry then decide (p ≤ requestDay) else decide (p ≤ requestDay + 10)

/-- Source: DL 34/2008 [anexo3] art. 8 n.ºs 4-5 (vigor 2026-12-01). Without the proof, the registry gives 10 days
to pay the 1 UC plus an equal surcharge (2 UC in all); if not paid the request is without effect. -/
def assistenteRequestStands (uc : Nat) (proofOnTime : Bool) (noticeDay : Nat)
    (latePayment : Option (Nat × Nat)) : Bool :=
  proofOnTime ||
    match latePayment with
    | none => false
    | some (day, amount) => decide (day ≤ noticeDay + 10 ∧ 2 * uc ≤ amount)

/-- Source: DL 34/2008 [anexo3] art. 8 n.º 6 (vigor 2026-12-01). A complainant liable for costs under CPP art. 520
pays a value set by the judge between 1 UC and 5 UC. -/
def denuncianteFeeInFrame (uc fee : Nat) : Bool := decide (uc ≤ fee ∧ fee ≤ 5 * uc)

/-- Source: DL 34/2008 [anexo3] art. 8 n.ºs 7-8 (vigor 2026-12-01). Challenging an administrative decision in a
contra-ordenação costs 1 UC when the coima was not paid beforehand, due within 10 days of the notice of the hearing
date (or of the order dispensing it). `none`: no fee. Returns (amount, last day). -/
def impugnacaoFee (uc : Nat) (coimaPaid : Bool) (noticeDay : Nat) : Option (Nat × Nat) :=
  if coimaPaid then none else some (uc, noticeDay + 10)

/-- Source: DL 34/2008 [anexo3] art. 8 n.ºs 9-10 (vigor 2026-12-01). In the other cases the taxa is paid at the
end, set by the judge within table iii; if the judge does not set it, it is twice the table minimum. -/
def otherCriminalTaxa (tableMin : Nat) : Option Nat → Nat
  | some fixed => fixed
  | none => 2 * tableMin

/-! ## Anexo III art. 9: separate acts and certificates (tenths of a cent) -/

/-- Source: DL 34/2008 [anexo3] art. 9 n.ºs 1-2 (vigor 2026-12-01). ½ UC per effective personal citation or
notification, posting of edicts or other separate diligence (plus transport), unless done by an agente de execução
who is not an oficial de justiça; ½ UC per postal citation to a legal person under CPC art. 246 n.º 9. -/
def separateActsFeeDeci (uc personalActs postalToLegalPersons transport : Nat) (byPrivateAgent : Bool) : Nat :=
  (if byPrivateAgent then 0 else personalActs * (5 * uc + 10 * transport)) + postalToLegalPersons * 5 * uc

/-- Source: DL 34/2008 [anexo3] art. 9 n.ºs 4, 5 e 8 (vigor 2026-12-01). Certificates and copies: the table v fee
plus 0,30 € per printed page (for a certificate, only pages of the documents it includes, not those written by the
registry); an automated certificate always costs 1/10 UC. -/
def certificateFeeDeci (uc tableV printedDocPages : Nat) (automated : Bool) : Nat :=
  if automated then uc else 10 * tableV + 300 * printedDocPages

/-- Source: DL 34/2008 [anexo3] art. 9 n.ºs 7 e 9 (vigor 2026-12-01). The n.º 4 fees are paid in advance within 10
days of notification (or at once in person); a download of digital copies from the electronic file is free. -/
def certificatePaymentDeadline (notifiedDay : Nat) : Nat := notifiedDay + 10

/-! ## Anexo III arts. 10, 27: taxa sancionatória and multas -/

/-- Source: DL 34/2008 [anexo3] art. 10 (vigor 1900-01-01). The taxa sancionatória excepcional is set by the judge
between 2 UC and 15 UC. -/
def taxaSancionatoriaInFrame (uc t : Nat) : Bool := decide (2 * uc ≤ t ∧ t ≤ 15 * uc)

inductive MultaCase | unspecified | exceptionallyGrave | badFaith
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 27 n.ºs 1-3 (vigor 2012-03-29). Frame of a multa (in cents): 0,5-5 UC when the
procedural law gives no amount, up to 10 UC in exceptionally grave cases, 2-100 UC for litigância de má fé. -/
def multaInFrame (uc : Nat) (c : MultaCase) (m : Nat) : Bool :=
  match c with
  | .unspecified => decide (uc ≤ 2 * m ∧ m ≤ 5 * uc)
  | .exceptionallyGrave => decide (uc ≤ 2 * m ∧ m ≤ 10 * uc)
  | .badFaith => decide (2 * uc ≤ m ∧ m ≤ 100 * uc)

/-- Source: DL 34/2008 [anexo3] art. 27 n.ºs 5-6 (vigor 2012-03-29). The same act cannot attract both a multa and
the taxa sancionatória; an autonomous appeal against an unlawful sanction is filed within 15 days of notice. -/
def sanctionsLawful (multa taxaSancionatoria : Bool) : Bool := !(multa && taxaSancionatoria)

/-- Source: DL 34/2008 [anexo3] art. 27 n.º 6 (vigor 2012-03-29). Last day of the autonomous appeal. -/
def sanctionAppealEnd (notifiedDay : Nat) : Nat := notifiedDay + 15

/-- Source: DL 34/2008 [anexo3] art. 28 n.ºs 1-3 (vigor 1900-01-01). Multas are due 10 days after the decision
becomes final (for an unrepresented party or mere intervener, only after a written notice: the term then runs from
it); unpaid, the multa moves to the conta with a 50 % surcharge (amount in half-cents). -/
def multaDue (unrepresented : Bool) (finalDay : Nat) (noticeDay : Option Nat) : Option Nat :=
  if unrepresented then noticeDay.map (· + 10) else some (finalDay + 10)

/-- Source: DL 34/2008 [anexo3] art. 28 n.º 3 (vigor 1900-01-01). Amount carried into the conta, in half-cents. -/
def unpaidMultaInContaHalf (multa : Nat) : Nat := 3 * multa

/-- Source: DL 34/2008 [anexo3] art. 28 n.º 4 (vigor 1900-01-01). Multas are always paid by the party that caused
them, regardless of exemption, legal aid or winning the case. -/
def multaPayerIsCauser (_exempt _legalAid _won : Bool) : Bool := true

/-! ## Anexo III art. 13: who pays, heavy-litigant companies -/

inductive Table | iA | iB | iC | ii | iiB
  deriving DecidableEq, Repr

/-- Source: DL 34/2008 [anexo3] art. 13 n.º 2 (vigor 2011-05-13). Under tables i-A and i-C the taxa is paid by each
party in two equal instalments, unless legal-aid law provides otherwise. -/
def instalments (t : Table) (legalAidOtherwise : Bool) : Nat :=
  if (t == .iA || t == .iC) && !legalAidOtherwise then 2 else 1

/-- Source: DL 34/2008 [anexo3] art. 13 n.ºs 3-4 (vigor 2011-05-13). A commercial company that filed 200 or more
precautionary measures, actions, procedures or enforcements in the previous year. -/
def heavyLitigant (commercialCompany : Bool) (filedPrevYear : Nat) : Bool :=
  commercialCompany && decide (200 ≤ filedPrevYear)

/-- Source: DL 34/2008 [anexo3] art. 13 n.º 5 (vigor 2011-05-13). The annual Ministry of Justice
list: commercial companies that filed more than 200 actions, procedures or enforcements. Whether
«procedimentos» covers the precautionary measures is left to the caller. -/
def onAnnualList (commercialCompany : Bool) (actionsProcsEnforcements : Nat) : Bool :=
  commercialCompany && decide (200 < actionsProcsEnforcements)

/-- Source: DL 34/2008 [anexo3] art. 13 n.º 3 (vigor 2011-05-13). Table for a filing by the company: heavy litigants
use i-C, or ii-B where the case is one of table ii. -/
def tableN3 (heavy inTableII : Bool) (base : Table) : Table :=
  if heavy then (if inTableII then .iiB else .iC) else base

/-- Source: DL 34/2008 [anexo3] art. 13 n.º 7 (vigor 2011-05-13). Table i-B for coligated parties, an intervener
adopting the pleadings of the party it joins, and assistentes in civil, administrative and tax proceedings. -/
def tableN7 (coligadaOrAdoptingOrAssistente : Bool) (base : Table) : Table :=
  if coligadaOrAdoptingOrAssistente then .iB else base

/-- Source: DL 34/2008 [anexo3] art. 13 n.º 6 (vigor 2011-05-13). When the payer is a commercial company found to be
under n.º 3, it is notified to pay the remainder within 10 days, failing which the taxa counts as unpaid. -/
def heavyRemainderPaid (noticeDay : Nat) (paidDay : Option Nat) : Bool :=
  match paidDay with | none => false | some d => decide (d ≤ noticeDay + 10)

/-- Finding: with exactly 200 filings in the previous year the company owes the aggravated table (n.º 3) but is not on
the annual list (n.º 5). -/
theorem art13_exactly200_heavy_but_unlisted :
    heavyLitigant true 200 = true ∧ onAnnualList true 200 = false := by decide

/-- Not claimed as a finding: only if «procedimentos» in n.º 5 does not cover the precautionary
measures, a company with 150 actions and 60 of those measures is a heavy litigant and still off the
list. -/
theorem art13_heavy_at_210_unlisted_at_150 :
    heavyLitigant true (150 + 60) = true ∧ onAnnualList true 150 = false := by decide

theorem art13_heavy_coligada_conflict :
    tableN3 true false .iA ≠ tableN7 true .iA := by decide

/-! ## Anexo III art. 14: when to pay -/

/-- Source: DL 34/2008 [anexo3] art. 14 n.º 3 (vigor 2026-12-01). Fine for late proof of the second instalment:
equal to the instalment, but at least 1 UC and at most 10 UC. -/
def secondInstalmentFine (uc instalment : Nat) : Nat := max uc (min instalment (10 * uc))

/-- Second-instalment situation (art. 14 n.ºs 2-4). -/
structure SecondInstalment where
  hearingNoticeDay : Nat
  paidDay : Option Nat
  legalAid : Bool
  /-- day of the registry's notice under n.º 3 -/
  registryNoticeDay : Nat
  /-- day the instalment plus fine was paid after that notice -/
  latePaidDay : Option Nat
  /-- day of the final hearing or other evidentiary step -/
  hearingDay : Nat

/-- Source: DL 34/2008 [anexo3] art. 14 n.º 2 (vigor 2026-12-01). Second instalment due within 10 days of the
notice of the final hearing. -/
def secondInstalmentOnTime (s : SecondInstalment) : Bool :=
  s.legalAid || match s.paidDay with | none => false | some d => decide (d ≤ s.hearingNoticeDay + 10)

/-- Source: DL 34/2008 [anexo3] art. 14 n.ºs 3-4 (vigor 2026-12-01). The party keeps its evidence unless, on the day
of the hearing or evidentiary step, the second instalment and fine are still unpaid (after the 10-day notice) and no
legal aid is shown; then the evidence it requested cannot be produced. -/
def evidenceBarred (s : SecondInstalment) : Bool :=
  !secondInstalmentOnTime s &&
    match s.latePaidDay with
    | none => true
    | some d => !decide (d ≤ s.registryNoticeDay + 10 ∧ d ≤ s.hearingDay)

/-- Source: DL 34/2008 [anexo3] art. 14 n.º 5 (vigor 2026-12-01). Without a final hearing, the second instalment
(unless dispensed under art. 15) goes into the final account. -/
def secondInstalmentInFinalAccount (hasHearing dispensed : Bool) : Bool := !hasHearing && !dispensed

/-- Source: DL 34/2008 [anexo3] art. 14 n.º 6 (vigor 2026-12-01). In a cause without compulsory lawyer, where the
party acts directly, payment is due only after a notice giving 10 days and the sanctions. -/
def directPartyDeadline (noticeDay : Option Nat) : Option Nat := noticeDay.map (· + 10)

/-- Source: DL 34/2008 [anexo3] art. 14 n.º 7 (vigor 2026-12-01). An unused payment proof loses validity 90 days
after issue. -/
def proofValid (issued day : Date) (used : Bool) : Bool :=
  used || decide (day.toDays ≤ issued.toDays + 90)

/-- Source: DL 34/2008 [anexo3] art. 14 n.ºs 7-8 (vigor 2026-12-01). Refund (or reissue) of an unused proof must be
requested to the IGFEJ within six months of issue; otherwise the amount reverts to the IGFEJ. -/
def revertsToIGFEJ (issued : Date) (requestDay : Option Date) : Bool :=
  match requestDay with
  | none => true
  | some r => !decide (r.toDays ≤ (Law.Prazos.addMonths issued 6).toDays)

/-! ## Anexo III art. 15: dispensation of prior payment -/

/-- Grounds of art. 15 n.º 1 still in force (b), c) revoked). -/
inductive Dispensa | stateInAdminTaxCourts | civilClaimAtLeast20UC | personalStatus | minors
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 15 n.º 1 a) (vigor 2026-12-01). The State, Regions and municipalities are
dispensed in administrative or tax courts, except in contractual or pre-contractual matters and employment
relations with State workers. -/
def stateDispensed (inAdminOrTaxCourt contractualOrLabour : Bool) : Bool :=
  inAdminOrTaxCourt && !contractualOrLabour

/-- Source: DL 34/2008 [anexo3] art. 15 n.º 1 d) (vigor 2026-12-01). Civil claim in criminal proceedings of 20 UC or
more: claimant and defendant dispensed of prior payment. -/
def civilClaimDispensed (claimValue uc : Nat) : Bool := decide (20 * uc ≤ claimValue)

/-- Art. 4 n.º 1 n) and art. 15 n.º 1 d) split every civil claim in criminal proceedings exactly in two. -/
theorem civilClaim_partition (v uc : Nat) :
    (civilClaimExempt v uc || civilClaimDispensed v uc) = true ∧
    (civilClaimExempt v uc && civilClaimDispensed v uc) = false := by
  unfold civilClaimExempt civilClaimDispensed
  by_cases h : v < 20 * uc <;> simp [h] <;> omega

/-- Source: DL 34/2008 [anexo3] art. 15 n.ºs 2-3 (vigor 2026-12-01). A dispensed party condemned at the end is
notified with the decision to pay within 10 days (even if appealable); if not condemned, the taxa goes to the losing
party in the final account. Returns the last day for the dispensed party, if it pays. -/
def dispensedPayment (condemned : Bool) (decisionNoticeDay : Nat) : Option Nat :=
  if condemned then some (decisionNoticeDay + 10) else none

/-! ## Anexo III art. 17: fixed remunerations -/

/-- Source: DL 34/2008 [anexo3] art. 17 n.º 4 (vigor 2026-12-01). The remuneration is the value indicated by the
provider if within the table iv limits, plus transport if requested before the hearing closes and no transport was
provided. `none`: indicated value outside the table. -/
def providerRemuneration (indicated tableMin tableMax transport : Nat)
    (requestedBeforeClose transportProvided : Bool) : Option Nat :=
  if tableMin ≤ indicated ∧ indicated ≤ tableMax then
    some (indicated + if requestedBeforeClose && !transportProvided then transport else 0)
  else none

/-- Source: DL 34/2008 [anexo3] art. 17 n.º 5 (vigor 2026-12-01). A witness is paid (table iv) only on request. -/
def witnessPaid (requested : Bool) : Bool := requested

/-- Source: DL 34/2008 [anexo3] art. 17 n.º 6 (vigor 2026-12-01). Cap, in units of 1/20 cent (5 %), for liquidators,
administrators and sellers: 5 % of the value of the cause or of the goods sold or administered, if that is lower. -/
def liquidatorCapTwentieths (causeValue goodsValue : Nat) : Nat := min causeValue goodsValue

/-- Source: DL 34/2008 [anexo3] art. 17 n.º 8 (vigor 2026-12-01). In work-accident and occupational-disease actions
the legally responsible person pays experts and diagnostic diligences even if exempt from costs. -/
def accidentExpertsPayer (_responsibleExempt : Bool) : Bool := true

/-! ## Anexo III arts. 20, 23: encargos -/

/-- Source: DL 34/2008 [anexo3] art. 20 n.º 1 (vigor 2026-12-01). Encargos are paid by the requesting party,
immediately or within 10 days of notice of the order. -/
def encargosDeadline (orderNoticeDay : Nat) : Nat := orderNoticeDay + 10

/-- Source: DL 34/2008 [anexo3] art. 20 n.º 2 (vigor 2026-12-01). The IGFEJ advances third-party expenses for ex
officio steps and where the requesting party is exempt or has legal aid. -/
def igfejAdvances (exOfficio exemptOrLegalAid : Bool) : Bool := exOfficio || exemptOrLegalAid

/-- Source: DL 34/2008 [anexo3] art. 23 n.º 2 (vigor 2012-03-29). Sanction for paying encargos in the 5 days after
the term: equal to the amount missing, at most 3 UC. -/
def lateEncargoSanction (uc missing : Nat) : Nat := min missing (3 * uc)

inductive OtherPartyReading | fromArt20Term | afterGracePeriod
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 23 n.ºs 1-3 (vigor 2012-03-29). Is the diligence carried out, given the day the
requesting party paid (with the sanction if late) and the day the other party paid instead? `noticeDay` is the
notice of art. 20 n.º 1. -/
def diligenceProceeds (r : OtherPartyReading) (noticeDay : Nat)
    (partyPaid otherPaid : Option Nat) (stillOpportune : Bool) : Bool :=
  let term := encargosDeadline noticeDay
  let otherStart := match r with | .fromArt20Term => term | .afterGracePeriod => term + 5
  (match partyPaid with
    | none => false
    | some d => decide (d ≤ term) || (stillOpportune && decide (d ≤ term + 5))) ||
  (match otherPaid with
    | none => false
    | some d => decide (otherStart < d ∧ d ≤ otherStart + 5))

theorem lateEncargoSanction_le (uc m : Nat) :
    lateEncargoSanction uc m ≤ m ∧ lateEncargoSanction uc m ≤ 3 * uc := by
  unfold lateEncargoSanction; omega

/-! ## Anexo III arts. 25, 26, 26-A: custas de parte -/

/-- Source: DL 34/2008 [anexo3] art. 25 n.º 1 (vigor 2018-10-30). The nota justificativa is sent within 10 days of
the decision becoming final (or of notice of full payment / proceeds of seizure); it can be rectified up to 10 days
after notice of the conta. Returns (send deadline, rectification deadline). -/
def notaDeadlines (triggerDay contaNoticeDay : Nat) : Nat × Nat := (triggerDay + 10, contaNoticeDay + 10)

/-- Source: DL 34/2008 [anexo3] art. 25 n.º 2 d) (vigor 2018-10-30). Lawyer's fees must be listed in the nota unless
they exceed the 26 n.º 3 c) value. -/
def feesMustBeListed (fees compensationValue : Nat) : Bool := decide (fees ≤ compensationValue)

/-- Kinds of taxa paid (art. 26 n.º 4). -/
inductive TaxaKind | main | incidentOrProcedure | multaOrPenalty | sancionatoria | heavyAggravation
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 26 n.º 4 (vigor 2019-04-27). Taxas counted in the sum of n.º 3 c): main and
incident/procedure taxas, excluding multas, penalties, taxa sancionatória and the art. 13 n.º 3 aggravation. -/
def countedTaxas : List (TaxaKind × Nat) → Nat
  | [] => 0
  | (k, a) :: r => (if k == .main || k == .incidentOrProcedure then a else 0) + countedTaxas r

/-- Inputs of art. 26 n.º 3. -/
structure PartyCosts where
  winnerTaxas : List (TaxaKind × Nat)
  loserTaxas : List (TaxaKind × Nat)
  /-- proportion won, `wonNum / wonDen` -/
  wonNum : Nat
  wonDen : Nat
  winnerEncargos : Nat
  agentFees : Nat
  /-- lawyer or agente de execução constituted (art. 25 n.º 3: a public entity's in-house jurist counts) -/
  representative : Bool
  notaPresented : Bool
  /-- fees listed in the nota (art. 25 n.º 2 d)); `none` when not listed -/
  listedFees : Option Nat

/-- Source: DL 34/2008 [anexo3] art. 26 n.ºs 3 c) e 5 (vigor 2019-04-27). Compensation for lawyer's fees: 50 % of the
counted taxas of both parties, reduced to the listed fees when these are lower, nothing without a representative. -/
def feeCompensation (p : PartyCosts) : Nat :=
  if p.representative && p.notaPresented then
    match p.listedFees with
    | some f => min ((countedTaxas p.winnerTaxas + countedTaxas p.loserTaxas) / 2) f
    | none => (countedTaxas p.winnerTaxas + countedTaxas p.loserTaxas) / 2
  else 0

/-- Source: DL 34/2008 [anexo3] art. 26 n.º 3 a)-d) (vigor 2019-04-27). Custas de parte owed by the losing party. -/
def partyCosts (p : PartyCosts) : Nat :=
  countedTaxas p.winnerTaxas * p.wonNum / p.wonDen + p.winnerEncargos + feeCompensation p + p.agentFees

theorem feeCompensation_bounds (p : PartyCosts) :
    2 * feeCompensation p ≤ countedTaxas p.winnerTaxas + countedTaxas p.loserTaxas ∧
    ∀ f, p.listedFees = some f → feeCompensation p ≤ f := by
  unfold feeCompensation
  constructor
  · split
    · split <;> omega
    · omega
  · intro f hf
    split
    · simp only [hf]; omega
    · omega

inductive Party | loser | winner | igfej
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 26 n.º 6 (vigor 2019-04-27). Who reimburses the winner's taxas: the IGFEJ when
the loser is the MP or has full legal aid; otherwise the loser. -/
def taxaReimburser (loserIsMPOrLegalAid : Bool) : Party :=
  if loserIsMPOrLegalAid then .igfej else .loser

/-- Source: DL 34/2008 [anexo3] art. 26 n.º 7 (vigor 2019-04-27). Who receives the custas de parte: the IGFEJ when
the winner has full legal aid; otherwise the winner. -/
def partyCostsRecipient (winnerLegalAid : Bool) : Party :=
  if winnerLegalAid then .igfej else .winner

/-- Source: DL 34/2008 [anexo3] art. 26-A n.ºs 1-3 (vigor 2019-04-27). Complaint against the nota: filed within 10
days of notice to the other party, with deposit of the full nota; the judge decides within 10 days; one level of
appeal if the nota exceeds 50 UC. -/
def notaComplaintAdmissible (noticeDay filedDay deposit notaValue : Nat) : Bool :=
  decide (filedDay ≤ noticeDay + 10 ∧ notaValue ≤ deposit)

/-- Source: DL 34/2008 [anexo3] art. 26-A n.º 3 (vigor 2019-04-27). Appeal from the decision on the nota. -/
def notaAppealable (uc notaValue : Nat) : Bool := decide (notaValue > 50 * uc)

/-! ## Anexo III arts. 29, 31: the conta -/

inductive ProcessKind | insolvency | enforcement | other
  deriving DecidableEq

/-- Facts for art. 29 n.º 1 a)-d). -/
structure ContaFacts where
  kind : ProcessKind
  nothingOwed : Bool
  massHasFunds : Bool
  agentIsOficial : Bool
  nothingToAccount : Bool
  responsibleHasLegalAid : Bool

def dispA (f : ContaFacts) : Bool := f.nothingOwed
def dispB (f : ContaFacts) : Bool := f.kind == .insolvency && !f.massHasFunds
def dispC (f : ContaFacts) : Bool := f.kind == .enforcement && !f.agentIsOficial && f.nothingToAccount
def dispD (f : ContaFacts) : Bool := f.responsibleHasLegalAid

/-- Source: DL 34/2008 [anexo3] art. 29 n.º 1 (vigor 2022-04-11). The conta is drawn up within 10 days of the
trigger, unless one of a)-d) applies. `none`: dispensed. -/
def contaDeadline (f : ContaFacts) (triggerDay : Nat) : Option Nat :=
  if dispA f || dispB f || dispC f || dispD f then none else some (triggerDay + 10)

theorem art29_conjunctive_unreachable (f : ContaFacts) :
    (dispA f && dispB f && dispC f && dispD f) = false := by
  cases f with
  | mk k _ _ _ _ _ => cases k <;> simp [dispA, dispB, dispC, dispD]

inductive Complainant | responsible | intervener | mp
  deriving DecidableEq

/-- Source: DL 34/2008 [anexo3] art. 31 n.º 3 (vigor 2012-03-29). Who may complain against the conta and until when:
the responsible party within the voluntary payment period while not paid; any intervener up to 10 days after
receiving any sum; the MP within 10 days of the n.º 1 notice. -/
def contaComplaintOnTime : Complainant → (day voluntaryEnd receiptDay noticeDay : Nat) → (paid : Bool) → Bool
  | .responsible, d, v, _, _, paid => !paid && decide (d ≤ v)
  | .intervener, d, _, r, _, _ => decide (d ≤ r + 10)
  | .mp, d, _, _, n, _ => decide (d ≤ n + 10)

/-- Source: DL 34/2008 [anexo3] art. 31 n.ºs 1, 4, 5 e 6 (vigor 2012-03-29). The conta is notified for reform,
complaint or payment within 10 days; the clerk answers a complaint within 5 days; a second complaint needs the
deposit of the costs owed; one level of appeal above 50 UC. Returns whether a complaint is admissible. -/
def secondComplaintAdmissible (isSecond depositedOwed : Bool) : Bool := !isSecond || depositedOwed

/-- Source: DL 34/2008 [anexo3] art. 31 n.º 6 (vigor 2012-03-29). Appeal from the decision on a complaint or on the
clerk's doubts when the amount exceeds 50 UC. -/
def contaAppealable (uc amount : Nat) : Bool := decide (amount > 50 * uc)

/-- Source: DL 34/2008 [anexo3] art. 31 n.ºs 8-9 (vigor 2012-03-29). A repayment due after reform is deducted from
next month's transfers to the debtor entity; if impossible, it is returned within 10 days of notice. `none`:
deducted. -/
def repaymentDeadline (deductible : Bool) (noticeDay : Nat) : Option Nat :=
  if deductible then none else some (noticeDay + 10)

end Law.Acts.DL_34_2008.P013
