import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 1796: DLR 8/2002/A (Azores regional supplements), DL 198/2012 (invoice and inventory reporting;
# goods-in-circulation regime), DL 43-B/2024 (Government Secretariat-General), DLR 17/2007/M (Madeira services
# organisation), DL 67/2020 (plant health)

## Articles formalized
* DLR 8/2002/A art. 2 (scope; who counts as a pensioner, PSI beneficiaries only with incapacity ≥ 80 %), art. 3
  (regional minimum wage = national + 5 %), art. 6 (complemento regional de pensão brackets by income in IAS,
  relevant income, excluded complements, n.º 6 bracket guarantee), art. 8 (proof deadlines, permanent residence,
  90-day window for new pensioners, late filing paid from the next month), art. 10 (remuneração complementar:
  base ≤ TRU level 27; pre-reforma keeps the agreed percentage), art. 11 (RCR brackets by TRU level, n.º 2 25 %
  addition when the IRS rate changes).
* DL 198/2012 decreto art. 3 (channels, day-5 deadline, nil return, AT availability, 4-year keeping, incentive
  eligibility, 25 February self-billing window), art. 3-A (inventory by 31 January / end of the next month,
  exemption under the simplified regime), art. 5 (retention to the end of the 15th year, destruction within six
  months); anexo art. 15 (provisional seizure, 5 working days), art. 16 (seizure of goods and vehicle, copies of the
  auto, 3 working days to notify the sender), art. 17 (15-day regularisation with halved coima, 30-day review).
* DL 43-B/2024 anexo I art. 5 (six deputies, ≤ 2 advisers + 1 secretary, 2-year commission, TRU levels 77/50,
  car rental ≤ 60 days), art. 5-A (≤ 9 communication consultants, 1/2/3-year commission, TS positions 1/2/7,
  supplement 10 or 20 %), art. 11 (núcleo coordinators paid 65 % of direção superior 1.º grau, recruitment pool).
* DLR 17/2007/M art. 22 (team-leader pay equal to director of services / head of division, exceptional pay capped at
  director of services), art. 23 (grades of posts), art. 36 (180-day restructuring deadline).
* DL 67/2020 art. 7 (registration duty and exception; 30 + 15 days to the prior inspection), art. 14 (48-hour
  notice; no inspections on weekends or holidays without authorised derogation).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). IAS, RMMG, TRU level values and the yearly reference
  amounts of art. 13 of DLR 8/2002/A are parameters. IAS fractions are compared exactly (`2·income ≤ IAS`,
  `1000·income ≤ 1446·IAS`).
* DLR 8/2002/A art. 6 n.º 2 h) reads «no caso de pensionistas no caso de pensionista portador de deficiência»
  (duplicated words in the DB text). It is read as limiting h) to disabled pensioners; a non-disabled pensioner above
  1,598 IAS gets nothing (`h_only_disabled`).
* Art. 6 n.º 6: the guarantee applies on request when the year-on-year fall of the complement exceeds the income
  increase; it keeps the previous bracket's percentage, applied to the current year's reference amount.
* Art. 8 n.º 4 is ambiguous on whether "nesta se situando a sua residência habitual" and the tax registration
  qualify both alternatives or only the 183-day one; both readings are encoded (`residence_readings_differ`).
* Art. 11 n.º 2: "25 % do quantitativo referido no mesmo número" is read as 25 % of the reference monthly amount of
  n.º 1 (art. 13 amount); the alternative (25 % of the effective amount) is encoded and compared
  (`irs_addition_readings_differ`).
* DLR 8/2002/A art. 8: days are calendar days with `Date.addDays` (the period ends on trigger + n).
  Working-day periods take the number of working days elapsed as an input. "Até <data>" is
  inclusive.
* DL 198/2012 arts. 3, 3-A and 5: a date for an act that falls on a Sunday or holiday passes to the
  next working day (Código Civil, art. 279 e)), `passaFim`. A Saturday does not pass.
* DL 198/2012 art. 3 n.os 2 and 9: a limit in August runs to the 31st, «independentemente de ser
  útil» (LGT, art. 57-A n.º 1), because giving information is one of the «obrigações acessórias» of
  LGT art. 31 n.º 2. The other reading: art. 57-A n.º 1 is only for the payment and the
  declarations of the tax, and the limit is 5 August. For art. 3-A the rule changes nothing: a limit
  in August is already the 31st, and it passes if it is a Sunday.
* DL 198/2012 anexo art. 17 n.os 1, 7 and 9: consecutive days, and an end on a day when the services
  are closed, a Saturday included, passes to the next working day (CPPT, art. 20 n.º 1). The other
  reading: «15 dias» are two weeks (Código Civil, art. 279 d)), which can end
  earlier.
* DL 198/2012 anexo art. 17 n.º 1: the payment has the coima reduced to half, so an end in August
  passes to the first working day of September (LGT, art. 57-A n.º 2, «direito à redução de
  coimas»).
  The other reading: that rule is only for the reductions of the RGIT.
* LGT art. 57-A is applied from 2022: the DB has only the text in force since 2022-06-28.
* DL 198/2012 anexo arts. 15 n.º 3 and 17 n.º 5: the proof made within the five working days ends
  the provisional seizure, and the auto is archived. The other reading: art. 17 n.º 5 has no
  period, and a later proof still archives the auto.
* DLR 17/2007/M art. 36: entry into force is the 1st day of the month after publication (art. 38, read from the DB;
  publication 2007-11-12 from the DB header), so 2007-12-01.

## Findings
None.

## Notes (not findings)
* DLR 8/2002/A art. 6 n.º 2 skips d) (revoked); the brackets stay contiguous from 0 to 1,598 IAS (3,886 IAS for
  disabled pensioners), and both percentage tables are non-increasing (`cpPct_antitone`, `rcrPct_antitone`), so the
  only discontinuities are the bracket steps, which n.º 6 (art. 6) mitigates on request (`guarantee_at_half_ias`).
* DLR 8/2002/A art. 12 (not in this batch) still refers to "índices referidos no n.º 2 do artigo anterior", but art.
  11 n.º 2 now speaks of the IRS rate, not índices (harmless leftover; mentioned only because art. 11 cites levels).
* DL 198/2012 anexo art. 16 n.º 2 cites art. 886.º-C of the Código de Processo Civil, in the
  numbering before 2013. It is now art. 814 of Lei 41/2013 («Venda antecipada de bens»); harmless.
* DL 198/2012 art. 3 n.º 3 cites Portaria 321-A/2007 "alterada pela Portaria n.º 1192/2009", while n.º 1 b) says
  "na sua redação atual"; no effect on the rule.
* DLR 17/2007/M art. 36 n.º 2 and DL 43-B/2024 anexo art. 5-A n.º 5 ("está isento" in the singular) are drafting
  slips; art. 36's deadline is spent (2008-05-29).
* The cross-reference "artigo 4.º" in DLR 8/2002/A art. 8 n.º 2-3 is the foreign-pension case (art. 4 n.º 2, read
  from the DB); encoded as a Bool.

## Left out
DL 198/2012 art. 3 n.º 4 (data model contents, a list for the AT), n.º 10 and n.º 12 (permissions with no
computable consequence); the RGIT art. 117 coima frames (not in this batch); DL 43-B/2024 art. 14, 15 and anexo
art. 12 (triaged).
-/

namespace Law.Acts.Varios.P1796
open Law
open Law.Prazos (calendario passaFim roll)

/-! ## Date helpers -/

/-- (year, month) of the month after `t`. -/
def nextYM (t : Date) : Nat × Nat := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)

/-- Day `d` of the month after `t`. -/
def dayOfNextMonth (t : Date) (d : Nat) : Date := ⟨(nextYM t).1, (nextYM t).2, d⟩

/-- Last day of the month after `t`. -/
def endOfNextMonth (t : Date) : Date :=
  ⟨(nextYM t).1, (nextYM t).2, Date.daysInMonth (nextYM t).1 (nextYM t).2⟩

/-! ## DLR 8/2002/A art. 2 — scope -/

/-- Kinds of benefit that make someone a pensioner under art. 2 n.º 3. -/
inductive Benefit
  | pensaoSS | pensaoCGA | pensaoSocial | doencaProfissional | sobrevivencia | acidenteTrabalho
  | outroSistema | psi
  deriving DecidableEq, Repr

/-- Source: DLR 8/2002/A [decreto] art. 2 n.º 3 (vigor 2018-01-08). Every listed pension counts; the prestação social de inclusão counts only with a multipurpose-certificate incapacity ≥ 80 %. -/
def isPensionista (b : Benefit) (incapacityPct : Nat) : Bool :=
  match b with
  | .psi => decide (80 ≤ incapacityPct)
  | _ => true

/-- Persons named in art. 2 n.º 1. -/
inductive Person
  | trabalhador          -- any sector, domestic service included (n.º 2)
  | funcionario | agente | contratadoTermoCerto
  | pensionista (b : Benefit) (incapacityPct : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 8/2002/A [decreto] art. 2 n.º 1 (vigor 2018-01-08). Scope: workers; funcionários, agentes and fixed-term contractors of the regional and local administration; pensioners (n.º 3) with permanent residence in the Azores. -/
def inScope (p : Person) (regionalOrLocalAdmin permanentResidence : Bool) : Bool :=
  match p with
  | .trabalhador => true
  | .funcionario | .agente | .contratadoTermoCerto => regionalOrLocalAdmin
  | .pensionista b i => isPensionista b i && permanentResidence

theorem psi_threshold : isPensionista .psi 79 = false ∧ isPensionista .psi 80 = true := by decide

/-! ## DLR 8/2002/A art. 3 — regional minimum wage -/

/-- Source: DLR 8/2002/A [decreto] art. 3 (vigor 1900-01-01). Azores minimum wage = national minimum wage + 5 %, in units of 10⁻⁵ cent (exact). -/
def minWageAzores (rmmg : Cents) : Int := scaled rmmg 105000

/-! ## DLR 8/2002/A art. 6 — complemento regional de pensão -/

/-- Monthly income items of a pensioner. -/
structure PensionerIncome where
  pensao : Cents
  psi : Cents
  trabalho : Cents
  contaPropria : Cents
  /-- complemento por dependência, por cônjuge a cargo, CSI and analogous: excluded (n.º 5). -/
  complementosExcluidos : Cents

/-- Source: DLR 8/2002/A [decreto] art. 6 n.º 3 (vigor 1900-01-01). Relevant monthly income: pension, PSI, work and self-employment; the complements of n.º 5 are excluded. -/
def relevantIncome (i : PensionerIncome) : Cents := i.pensao + i.psi + i.trabalho + i.contaPropria

/-- Source: DLR 8/2002/A [decreto] art. 6 n.º 2 (vigor 1900-01-01). Percentage of the reference amount by monthly income in IAS (a 153 %, b 134 %, c 119 %, e 105 %, f 95 %, g 70 %, h 50 % only for disabled pensioners up to 3,886 IAS); 0 = no complement. -/
def cpPct (ias income : Cents) (disabled : Bool) : Rate :=
  if 2 * income ≤ ias then 153000
  else if 3 * income ≤ 2 * ias then 134000
  else if income ≤ ias then 119000
  else if 1000 * income ≤ 1446 * ias then 105000
  else if 1000 * income ≤ 1510 * ias then 95000
  else if 1000 * income ≤ 1598 * ias then 70000
  else if disabled && decide (1000 * income ≤ 3886 * ias) then 50000
  else 0

/-- Source: DLR 8/2002/A [decreto] art. 6 n.º 1 (vigor 1900-01-01). Effective monthly complement: reference amount (fixed yearly under art. 13) times the bracket percentage, in 10⁻⁵ cent. -/
def cpAmount (reference ias income : Cents) (disabled : Bool) : Int :=
  scaled reference (cpPct ias income disabled)

/-- Source: DLR 8/2002/A [decreto] art. 6 n.º 6 (vigor 1900-01-01). On request, if the fall of the complement against the previous year exceeds the income increase, the previous bracket is kept (its percentage applied to this year's reference amount). -/
def cpWithGuarantee (requested disabled : Bool) (ias refPrev refNow incPrev incNow : Cents)
    (pctPrev : Rate) : Int :=
  let now := cpAmount refNow ias incNow disabled
  let prev := scaled refPrev pctPrev
  if requested && decide (prev - now > 100000 * (incNow - incPrev)) then scaled refNow pctPrev else now

/-- Higher income never gives a higher percentage (no bracket inversion). -/
theorem cpPct_antitone (ias a b : Cents) (d : Bool) (hab : a ≤ b) :
    cpPct ias b d ≤ cpPct ias a d := by
  unfold cpPct
  unfold Cents Rate at *
  cases d <;> simp only [Bool.false_and, Bool.true_and, decide_eq_true_eq, Bool.false_eq_true,
    if_false] <;> repeat' (first | omega | split)

/-- h) covers only disabled pensioners: just above 1,598 IAS a non-disabled pensioner drops from 70 % to nothing. -/
theorem h_only_disabled (ias : Cents) (h : 0 < ias) :
    cpPct (1000 * ias) (1598 * ias + 1) false = 0 ∧ cpPct (1000 * ias) (1598 * ias + 1) true = 50000 ∧
    cpPct (1000 * ias) (1598 * ias) false = 70000 := by
  refine ⟨?_, ?_, ?_⟩ <;> unfold cpPct <;> unfold Cents Rate at * <;>
    simp only [Bool.false_and, Bool.true_and, decide_eq_true_eq, Bool.false_eq_true, if_false] <;>
    repeat' (first | omega | split)

/-- The n.º 6 guarantee bites at the half-IAS step: one extra cent of income would cost 19 % of the reference
amount, so on request the 153 % bracket is kept. -/
theorem guarantee_at_half_ias :
    cpAmount 10000 100000 50001 false = 10000 * 134000 ∧
    cpWithGuarantee true false 100000 10000 10000 50000 50001 153000 = 10000 * 153000 ∧
    cpWithGuarantee false false 100000 10000 10000 50000 50001 153000 = 10000 * 134000 := by decide

/-! ## DLR 8/2002/A art. 8 — proof of income and residence -/

/-- Source: DLR 8/2002/A [decreto] art. 8 n.º 1 (vigor 2019-02-13). Proof of pension income is due January to March; extended by three months (to 30 June) for foreign-pension beneficiaries (art. 4) who show a copy of their request abroad (n.º 2). -/
def proofDeadline (year : Nat) (foreignPensioner copyOfForeignRequest : Bool) : Date :=
  if foreignPensioner && copyOfForeignRequest then ⟨year, 6, 30⟩ else ⟨year, 3, 31⟩

/-- Source: DLR 8/2002/A [decreto] art. 8 n.º 1 (vigor 2019-02-13). Proof filed in time (from 1 January to the deadline); pensions known ex officio need no proof. -/
def proofOnTime (year : Nat) (foreign copy knownExOfficio : Bool) (filed : Date) : Bool :=
  knownExOfficio || decide (⟨year, 1, 1⟩ ≤ filed ∧ filed ≤ proofDeadline year foreign copy)

/-- Source: DLR 8/2002/A [decreto] art. 8 n.º 3 (vigor 2019-02-13). Foreign-pension beneficiaries must also prove permanent residence, except prolonged illness or displaced students duly proven (n.º 5). -/
def residenceProofRequired (foreignPensioner prolongedIllness displacedStudent : Bool) : Bool :=
  foreignPensioner && !prolongedIllness && !displacedStudent

/-- Source: DLR 8/2002/A [decreto] art. 8 n.º 4 (vigor 2019-02-13). Permanent residence; `wide` = habitual residence and tax registration qualify both alternatives, otherwise only the 183-day one. -/
def permanentResidence (wide : Bool) (residesInRegion : Bool) (daysPresent : Nat)
    (habitualThere taxRegisteredThere : Bool) : Bool :=
  if wide then (residesInRegion || decide (daysPresent > 183)) && habitualThere && taxRegisteredThere
  else residesInRegion || (decide (daysPresent > 183) && habitualThere && taxRegisteredThere)

theorem residence_readings_differ :
    permanentResidence true true 0 false false = false ∧ permanentResidence false true 0 false false = true ∧
    permanentResidence true false 183 true true = false := by decide

/-- Source: DLR 8/2002/A [decreto] art. 8 n.º 6 (vigor 2019-02-13). A new pensioner or PSI
beneficiary files the request with the documents within the ninety days after becoming one, and
not before: «nos noventa dias subsequentes». -/
def newPensionerOnTime (became filed : Date) : Bool :=
  decide (became ≤ filed) && decide (filed ≤ Date.addDays became 90)

/-- A pensioner since 1 March 2026: a request of 28 February does not count. -/
example : newPensionerOnTime ⟨2026, 3, 1⟩ ⟨2026, 2, 28⟩ = false ∧
    newPensionerOnTime ⟨2026, 3, 1⟩ ⟨2026, 3, 1⟩ = true := by decide +kernel

/-- Source: DLR 8/2002/A [decreto] art. 8 n.º 7 (vigor 2019-02-13). Late request or documents are still accepted; the complement is then processed from the month after filing. -/
def lateFirstMonth (filed : Date) : Nat × Nat := nextYM filed

theorem late_december_filing : lateFirstMonth ⟨2025, 12, 31⟩ = (2026, 1) := by decide

/-! ## DLR 8/2002/A art. 10-11 — remuneração complementar regional -/

/-- Source: DLR 8/2002/A [decreto] art. 10 n.º 1 (vigor 2024-12-31). Regional and local public workers whose base pay is at most TRU level 27 receive the complementary pay (`tru l` = value of level `l`). -/
def rcrEligible (tru : Nat → Cents) (base : Cents) : Bool := decide (base ≤ tru 27)

/-- Source: DLR 8/2002/A [decreto] art. 11 n.º 1 (vigor 2024-12-31). Percentage of the reference amount by TRU level of base pay (100 % up to level 5, then 90, 80, 70, 60, 55, 45, 35, 25 %); 0 above level 27 (art. 10). -/
def rcrPct (tru : Nat → Cents) (base : Cents) : Rate :=
  if base ≤ tru 5 then 100000
  else if base ≤ tru 6 then 90000
  else if base ≤ tru 7 then 80000
  else if base ≤ tru 9 then 70000
  else if base ≤ tru 11 then 60000
  else if base ≤ tru 13 then 55000
  else if base ≤ tru 15 then 45000
  else if base ≤ tru 21 then 35000
  else if base ≤ tru 27 then 25000
  else 0

/-- Source: DLR 8/2002/A [decreto] art. 10 n.º 2 (vigor 2024-12-31). Workers in pre-reforma keep the complementary pay at the percentage set in their pre-reforma agreement. -/
def rcrPctFor (tru : Nat → Cents) (base : Cents) (preReformaPct : Option Rate) : Rate :=
  match preReformaPct with
  | some p => p
  | none => rcrPct tru base

/-- Source: DLR 8/2002/A [decreto] art. 11 n.º 2 (vigor 2024-12-31). Monthly RCR with the addition granted on request when the RCR changes the IRS rate: 25 % of the n.º 1 reference amount (`ofEffective` = 25 % of the effective amount instead). In 10⁻⁵ cent. -/
def rcrAmount (tru : Nat → Cents) (reference base : Cents) (irsRateChanged requested ofEffective : Bool) : Int :=
  let eff := scaled reference (rcrPct tru base)
  let add := if ofEffective then eff * 25000 / 100000 else scaled reference 25000
  if irsRateChanged && requested && rcrPct tru base ≠ 0 then eff + add else eff

theorem rcr_eligible_iff_pct (tru : Nat → Cents) (base : Cents)
    (hmono : tru 5 ≤ tru 6 ∧ tru 6 ≤ tru 7 ∧ tru 7 ≤ tru 9 ∧ tru 9 ≤ tru 11 ∧ tru 11 ≤ tru 13 ∧
      tru 13 ≤ tru 15 ∧ tru 15 ≤ tru 21 ∧ tru 21 ≤ tru 27) :
    rcrEligible tru base = true ↔ rcrPct tru base ≠ 0 := by
  unfold rcrEligible rcrPct
  unfold Cents Rate at *
  simp only [decide_eq_true_eq]
  repeat' (first | omega | split)

/-- Higher base pay never gives a higher RCR percentage (whatever the TRU values). -/
theorem rcrPct_antitone (tru : Nat → Cents) (a b : Cents) (hab : a ≤ b) :
    rcrPct tru b ≤ rcrPct tru a := by
  unfold rcrPct
  unfold Cents Rate at *
  repeat' (first | omega | split)

/-- The two readings of the n.º 2 addition differ for anyone not in the 100 % bracket. -/
theorem irs_addition_readings_differ :
    let tru : Nat → Cents := fun l => 100000 * l
    rcrAmount tru 10000 2500000 true true false = 10000 * 25000 + 10000 * 25000 ∧
    rcrAmount tru 10000 2500000 true true true = 10000 * 25000 + 10000 * 25000 / 4 := by decide

/-! ## DL 198/2012 art. 3 — reporting of invoice data -/

/-- Reporting channels of n.º 1 (d revoked). -/
inductive Channel | tempoReal | saft | portal
  deriving DecidableEq, Repr

/-- Source: DL 198/2012 [decreto] art. 3 n.º 3 (vigor 2022-12-22). Taxpayers obliged to produce the SAF-T (PT) must use a) real time or b) SAF-T file; others may also use c) the portal. -/
def channelAllowed (saftObliged : Bool) : Channel → Bool
  | .tempoReal | .saft => true
  | .portal => !saftObliged

/-- Source: DL 198/2012 [decreto] art. 3 n.ºs 2, 9 (vigor 2022-12-22). Invoice data, or the nil
return of a month without documents, are due by day 5 of the next month. In August the limit is the
31st. Source: DL 398/1998 [anexo] art. 57-A n.º 1 (vigor 2022-06-28). -/
def reportDeadline (issueOrMonth : Date) : Date :=
  let limit := dayOfNextMonth issueOrMonth 5
  if limit.m = 8 ∧ 2022 ≤ limit.y then ⟨limit.y, 8, 31⟩ else passaFim limit

/-- The invoices of September are due on 6 October, because the 5th is a holiday; those of July, on
31 August; those of August 2027, on Monday, 6 September. -/
example : reportDeadline ⟨2026, 9, 10⟩ = ⟨2026, 10, 6⟩ ∧
    reportDeadline ⟨2026, 7, 10⟩ = ⟨2026, 8, 31⟩ ∧
    reportDeadline ⟨2027, 8, 10⟩ = ⟨2027, 9, 6⟩ := by decide +kernel

/-- Source: DL 198/2012 [decreto] art. 3 n.º 5 (vigor 2022-12-22). The AT makes the data of the
listed sectors' invoices available to individuals by the end of the month after issue. -/
def atAvailability (issue : Date) : Date := passaFim (endOfNextMonth issue)

/-- Sectors of n.º 5 (CAE Rev. 3). -/
inductive Sector | g4520 | g45402 | secI | s9602 | other
  deriving DecidableEq, Repr

/-- Source: DL 198/2012 [decreto] art. 3 n.º 5 (vigor 2022-12-22). Invoices whose issuer is classed in one of the listed sectors are made available by the AT. -/
def listedSector : Sector → Bool
  | .other => false
  | _ => true

/-- Source: DL 198/2012 [decreto] art. 3 n.º 6 (vigor 2022-12-22). Invoices registered by the buyer must be kept for four years from the end of the year of acquisition. -/
def keepInvoiceUntil (acquisition : Date) : Date := ⟨acquisition.y + 4, 12, 31⟩

/-- Source: DL 198/2012 [decreto] art. 3 n.º 7 (vigor 2022-12-22). Invoice eligible for the tax incentive: issuer in a listed sector; if the issuer is also in other sectors the buyer must have flagged it; a buyer who is a VAT taxpayer must have flagged non-business purchases, otherwise none is eligible (n.º 8). -/
def incentiveEligible (sec : Sector) (issuerInOtherSectors flaggedByBuyer : Bool)
    (buyerVatTaxpayer flaggedNonBusiness : Bool) : Bool :=
  listedSector sec && (!issuerInOtherSectors || flaggedByBuyer) && (!buyerVatTaxpayer || flaggedNonBusiness)

/-- Source: DL 198/2012 [decreto] art. 3 n.º 11 (vigor 2022-12-22). Self-billed invoices (CIVA
art. 29 n.º 15) are reported by the buyer; the supplier may flag those that are not theirs until
25 February of the year after issue. -/
def selfBillingFlagDeadline (issue : Date) : Date := passaFim ⟨issue.y + 1, 2, 25⟩

/-- In every month of 2022 to 2051, the last day for the AT to show the data to the individual is
never before the last day of the issuer to report. It compares the two limits, and not the day on
which the data are in fact shown. -/
theorem report_before_availability_2022_2051 :
    ∀ y : Fin 30, ∀ m : Fin 12,
      reportDeadline ⟨2022 + y, m + 1, 1⟩ ≤ atAvailability ⟨2022 + y, m + 1, 1⟩ := by
  decide +kernel

/-! ## DL 198/2012 art. 3-A — inventory -/

/-- Source: DL 198/2012 [decreto] art. 3-A n.ºs 1, 2 (vigor 2019-02-16). Valued inventory at the
last day of the previous year due by 31 January; for a tax period other than the calendar year, by
the end of the month after its end. -/
def inventoryDeadline (periodEnd : Date) (calendarYear : Bool) : Date :=
  passaFim (if calendarYear then ⟨periodEnd.y + 1, 1, 31⟩ else endOfNextMonth periodEnd)

/-- 31 January 2027 is a Sunday. -/
example : inventoryDeadline ⟨2026, 12, 31⟩ true = ⟨2027, 2, 1⟩ := by decide +kernel

/-- Source: DL 198/2012 [decreto] art. 3-A n.º 3 (vigor 2019-02-16). Duty applies to entities with organised accounts obliged to draw up an inventory, unless taxed under the simplified regime of IRS or IRC. -/
def inventoryDuty (residentOrPE organisedAccounts inventoryObliged simplified : Bool) : Bool :=
  residentOrPE && organisedAccounts && inventoryObliged && !simplified

/-- n.º 1 and n.º 2 agree on a year ending 31 December. -/
theorem inventory_rules_agree (y : Nat) :
    inventoryDeadline ⟨y, 12, 31⟩ true = inventoryDeadline ⟨y, 12, 31⟩ false := by
  simp [inventoryDeadline, endOfNextMonth, nextYM, Date.daysInMonth]

/-! ## DL 198/2012 art. 5 — retention -/

/-- Source: DL 198/2012 [decreto] art. 5 (vigor 2019-10-01). Invoice data of year `y` are kept until the end of the fifteenth year after it. -/
def retainUntil (y : Nat) : Date := ⟨y + 15, 12, 31⟩

/-- Source: DL 198/2012 [decreto] art. 5 (vigor 2019-10-01). They must then be destroyed within six
months, by 30 June of the sixteenth year after. -/
def destroyBy (y : Nat) : Date := passaFim ⟨y + 16, 6, 30⟩

/-- 30 June 2030 is a Sunday. -/
example : destroyBy 2014 = ⟨2030, 7, 1⟩ := by decide +kernel

/-! ## DL 198/2012 anexo art. 15-17 — seizure of goods in circulation -/

/-- Source: DL 198/2012 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Proof of origin or destination may be demanded when the holder declares the goods are not from a VAT taxpayer, when their nature, kind and quantity show no exclusion applies, or on founded suspicion of a tax offence. -/
def proofMayBeDemanded (declaredNotFromTaxpayer noExclusionByNature foundedSuspicion : Bool) : Bool :=
  declaredNotFromTaxpayer || noExclusionByNature || foundedSuspicion

inductive SeizureState | none | provisional | definitive | archived
  deriving DecidableEq, Repr

/-- Source: DL 198/2012 [anexo] arts. 15 n.º 3, 17 n.º 5 (vigor 1900-01-01). State of the seizure
`elapsed` working days after it. No seizure if proof is made at once. Otherwise it is provisional
for five working days; proof within them (on working day `proofDay`) archives it, and without that
proof it becomes definitive. -/
def seizureState (immediateProof : Bool) (proofDay : Option Nat) (elapsed : Nat) : SeizureState :=
  if immediateProof then .none
  else if proofDay.any (fun n => decide (n ≤ 5 ∧ n ≤ elapsed)) then .archived
  else if elapsed ≤ 5 then .provisional
  else .definitive

/-- Source: DL 198/2012 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Offences of art. 14 n.º 1-2 entail seizure of the goods and of the vehicle, unless the vehicle serves regular public transport or a concessionaire. -/
def vehicleSeized (offence publicRegularTransport : Bool) : Bool := offence && !publicRegularTransport

/-- Source: DL 198/2012 [anexo] art. 16 n.º 3 (vigor 1900-01-01). The auto is made in duplicate, or in triplicate when the depositary is not the driver or transporter (n.º 6). -/
def autoCopies (depositaryIsDriverOrTransporter : Bool) : Nat :=
  if depositaryIsDriverOrTransporter then 2 else 3

/-- Source: DL 198/2012 [anexo] art. 16 n.º 7 (vigor 1900-01-01). When the sender is not the transporter, the sender is notified within three working days. -/
def senderNotifiedInTime (senderIsTransporter : Bool) (workingDaysToNotice : Nat) : Bool :=
  senderIsTransporter || decide (workingDaysToNotice ≤ 3)

/-- Source: DL 198/2012 [anexo] art. 17 n.ºs 5, 6 (vigor 1900-01-01). The auto de apreensão is
archived when the seizure did not meet the requirements or the proof of art. 15 was made in time.
When the proof is manifestly impossible, the head of the finance office may also archive it, after
the inquiries that prove necessary. -/
def autoArchived (requirementsMissing proofMade proofImpossible inquiriesMade headArchives : Bool) :
    Bool :=
  requirementsMissing || proofMade || (proofImpossible && inquiriesMade && headArchives)

/-- The last of `n` consecutive days after `start`, passed to the next day when the services are
open. Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). -/
def taxProcedureEnd (start : Date) (n : Nat) : Date :=
  Date.ofDays (roll calendario.opn (start.toDays + n))

/-- Source: DL 198/2012 [anexo] art. 17 n.ºs 1, 9 (vigor 1900-01-01). Regularisation is possible
within 15 days of the seizure, of the notification of art. 16 n.º 7, or of the notification of the
director's order. An end in August passes to the first working day of September.
Source: DL 398/1998 [anexo] art. 57-A n.º 2 (vigor 2022-06-28). -/
def regularisationDeadline (start : Date) : Date :=
  let last := taxProcedureEnd start 15
  if last.m = 8 ∧ 2022 ≤ last.y then taxProcedureEnd ⟨last.y, 9, 1⟩ 0 else last

/-- Seizure of 1 May 2027: the 15th day is a Sunday. Seizure of 20 July 2027: the 15th day is 4
August, and the period runs to 1 September. -/
example : regularisationDeadline ⟨2027, 5, 1⟩ = ⟨2027, 5, 17⟩ ∧
    regularisationDeadline ⟨2027, 7, 20⟩ = ⟨2027, 9, 1⟩ := by decide +kernel

/-- Source: DL 198/2012 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Coima payable on timely regularisation: half the applicable coima; seizure costs are charged with it (n.º 2). -/
def regularisedPayment (coima costs : Cents) : Cents := coima / 2 + costs

/-- Source: DL 198/2012 [anexo] art. 17 n.º 7 (vigor 1900-01-01). The district director may alter
archiving decisions (n.ºs 5, 6) within 30 days. -/
def directorReviewDeadline (decision : Date) : Date := taxProcedureEnd decision 30

/-- After the five working days, the day of the proof decides: until the 5th the seizure is
archived, and from the 6th it stays definitive. -/
theorem seizure_cliff (n elapsed : Nat) (h : n ≤ elapsed) (h5 : 5 < elapsed) :
    seizureState false (some n) elapsed = if n ≤ 5 then .archived else .definitive := by
  have h' : ¬ elapsed ≤ 5 := by omega
  by_cases hn : n ≤ 5 <;> simp [seizureState, hn, h, h']

/-- Without proof, the seizure is provisional for the whole of the five working days. -/
theorem seizure_without_proof (elapsed : Nat) :
    seizureState false none elapsed = if elapsed ≤ 5 then .provisional else .definitive := by
  simp [seizureState]

/-! ## DL 43-B/2024 anexo I — Secretaria-Geral do Governo -/

/-- Source: DL 43-B/2024 [anexo] art. 5 n.º 1 (vigor 2025-12-25). Number of deputy secretaries-general. -/
def deputies : Nat := 6

/-- Source: DL 43-B/2024 [anexo] art. 5 n.º 4 (vigor 2025-12-25). Up to two advisers (with a degree) and one secretary in the secretary-general's office. -/
def officeValid (advisers secretaries : Nat) (advisersHaveDegree : Bool) : Bool :=
  decide (advisers ≤ 2 ∧ secretaries ≤ 1) && (advisers == 0 || advisersHaveDegree)

/-- Source: DL 43-B/2024 [anexo] art. 5 n.º 5 (vigor 2025-12-25). TRU level of advisers (77) and personal secretaries (50); commission of two years, renewable for equal periods. -/
def officePayLevel (adviser : Bool) : Nat := if adviser then 77 else 50

/-- Source: DL 43-B/2024 [anexo] art. 5 n.º 5 (vigor 2025-12-25). Commission term in years after `renewals` renewals. -/
def officeCommissionYears (renewals : Nat) : Nat := 2 * (renewals + 1)

/-- Source: DL 43-B/2024 [anexo] art. 5 n.º 9 d) (vigor 2025-12-25). Car rental for ministers' offices can be delegated to the secretary-general only for up to 60 days, and not in ministries supported by their own secretaria-geral (n.º 10). -/
def carRentalDelegable (days : Nat) (ministryHasOwnSG : Bool) : Bool := decide (days ≤ 60) && !ministryHasOwnSG

/-- Source: DL 43-B/2024 [anexo] art. 5-A n.º 1 (vigor 2025-12-25). Communication consultants: at most 9, with a degree (n.º 2), commission of 1, 2 or 3 years (n.º 3). -/
def consultantsValid (n : Nat) (allHaveDegree : Bool) (termYears : Nat) : Bool :=
  decide (n ≤ 9) && allHaveDegree && decide (termYears = 1 ∨ termYears = 2 ∨ termYears = 3)

/-- Source: DL 43-B/2024 [anexo] art. 5-A n.º 4 (vigor 2025-12-25). Pay: position 1, 2 or 7 of the técnico superior table, or the origin base pay if the consultant holds a permanent public post and opts for it. -/
def consultantPayValid (position : Nat) (optsForOrigin permanentPublicPost : Bool) : Bool :=
  (optsForOrigin && permanentPublicPost) || decide (position = 1 ∨ position = 2 ∨ position = 7)

/-- Source: DL 43-B/2024 [anexo] art. 5-A n.º 6 (vigor 2025-12-25). Permanent-availability supplement: none, or 10 % or 20 % of monthly gross base pay (in 10⁻⁵ cent); no overtime is due (n.º 5). -/
def consultantSupplement (base : Cents) (pct : Rate) : Option Int :=
  if pct = 0 ∨ pct = 10000 ∨ pct = 20000 then some (scaled base pct) else none

/-- Source: DL 43-B/2024 [anexo] art. 11 n.º 4 (vigor 2025-12-25). Núcleo coordinators (direção intermédia 3.º grau) are paid 65 % of the direção superior 1.º grau pay, in 10⁻⁵ cent. -/
def coordinatorPay (ds1Pay : Cents) : Int := scaled ds1Pay 65000

/-- Source: DL 43-B/2024 [anexo] art. 11 n.º 6 (vigor 2025-12-25). Coordinators are recruited among workers with a permanent public employment relationship who have the competence and experience required (judgment inputs). -/
def coordinatorEligible (permanentPublicEmployment competent experienced : Bool) : Bool :=
  permanentPublicEmployment && competent && experienced

/-! ## DLR 17/2007/M — Madeira services -/

/-- Source: DLR 17/2007/M [corpo] art. 22 n.º 3 (vigor 2012-08-31). Team-leader pay: equal to director of services or head of division; exceptionally another status, never above director of services (n.º 4). -/
def teamLeaderPayValid (pay ds cd : Cents) (exceptionalGrounded : Bool) : Bool :=
  pay == ds || pay == cd || (exceptionalGrounded && decide (pay ≤ ds))

theorem teamLeader_pay_capped (pay ds cd : Cents) (e : Bool) (hcd : cd ≤ ds)
    (h : teamLeaderPayValid pay ds cd e = true) : pay ≤ ds := by
  unfold teamLeaderPayValid at h
  unfold Cents at *
  simp only [Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

inductive Post | maximoCentral | coadjuvanteCentral | maximoDesconcentrado | diretorServicos | chefeDivisao
  deriving DecidableEq, Repr

inductive Grade | superior1 | superior2 | intermedia1 | intermedia2
  deriving DecidableEq, Repr

/-- Source: DLR 17/2007/M [corpo] art. 23 n.º 1 (vigor 1900-01-01). Grade of each post; heads of decentralised services are graded by their creating diploma (n.º 2), so `none`. -/
def gradeOf : Post → Option Grade
  | .maximoCentral => some .superior1
  | .coadjuvanteCentral => some .superior2
  | .maximoDesconcentrado => none
  | .diretorServicos => some .intermedia1
  | .chefeDivisao => some .intermedia2

/-- Source: DLR 17/2007/M [corpo] art. 38 (vigor 1900-01-01). Entry into force: 1st day of the month after publication (2007-11-12). -/
def dlr17EntryIntoForce : Date := ⟨2007, 12, 1⟩

/-- Source: DLR 17/2007/M [corpo] art. 36 n.º 2 (vigor 1900-01-01). Regional services must review their internal structures within 180 days of entry into force. -/
def restructuringDeadline : Date := Date.addDays dlr17EntryIntoForce 180

theorem restructuring_deadline_value : restructuringDeadline = ⟨2008, 5, 29⟩ := by decide +kernel

/-! ## DL 67/2020 — plant health -/

/-- Source: DL 67/2020 [corpo] art. 7 n.º 1 (vigor 2026-08-04). Professional operators exercising art. 65 n.º 1 activities must register with the DGAV unless already listed in another official register accessible to it. -/
def registrationRequired (art65Activity listedElsewhere : Bool) : Bool := art65Activity && !listedElsewhere

/-- Source: DL 67/2020 [corpo] art. 7 n.º 6 (vigor 2026-08-04). Notification for the prior inspection within 30 days of receiving the request; inspection within 15 days of notification. -/
def inspectionScheduleValid (received notified inspected : Date) : Bool :=
  decide (notified ≤ Date.addDays received 30 ∧ inspected ≤ Date.addDays notified 15)

/-- Source: DL 67/2020 [corpo] art. 7 n.º 9 (vigor 2026-08-04). Once suspension or revocation is notified, the authorised activities must stop at once. -/
def mayContinueActivity (suspensionOrRevocationNotified : Bool) : Bool := !suspensionOrRevocationNotified

/-- Using both periods in full, a request received on 2026-12-01 may lead to an inspection on 2027-01-15
(45 days), but not later. -/
theorem inspection_latest_example :
    inspectionScheduleValid ⟨2026, 12, 1⟩ ⟨2026, 12, 31⟩ ⟨2027, 1, 15⟩ = true ∧
    inspectionScheduleValid ⟨2026, 12, 1⟩ ⟨2026, 12, 31⟩ ⟨2027, 1, 16⟩ = false := by decide +kernel

/-- Source: DL 67/2020 [corpo] art. 14 n.º 1 (vigor 2026-08-04). Export inspections are requested at least 48 hours ahead (times in hours). -/
def requestTimely (requestHour inspectionHour : Nat) : Bool := decide (requestHour + 48 ≤ inspectionHour)

/-- Source: DL 67/2020 [corpo] art. 14 n.º 2 (vigor 2026-08-04). No inspections on Saturdays, Sundays or holidays, unless authorised in advance by the DGAV, the region or the ICNF (n.º 3, extra costs of art. 26). -/
def inspectionDayAllowed (day : Date) (holiday derogationAuthorised : Bool) : Bool :=
  derogationAuthorised || (decide (day.weekday < 5) && !holiday)

theorem saturday_needs_derogation :
    inspectionDayAllowed ⟨2026, 12, 12⟩ false false = false ∧
    inspectionDayAllowed ⟨2026, 12, 12⟩ false true = true := by decide +kernel

end Law.Acts.Varios.P1796
