import Law.Common
import Law.Prazos.Counting

/-!
# DL 62/2020 (national gas system), Anexos I, II and IV (concession bases), batch 035

## Articles formalized
* Anexo I Base XLV (rescission by the grantor: grounds a)–i), force majeure, cure notice unless non-curable,
  creditors' notice of at most three months, immediate effect, free transfer and loss of the caução).
* Anexo II (underground storage concession): Base III (term ≤ 30 years, renewal notice ≥ 2 years before the end),
  Base XI (encumbrance/transfer of concession assets: write-off with tacit approval after 30 days, ministerial
  authorization for immovables, nullity), Base XIV (registered shares; transfer/encumbrance needs authorization,
  tacit after 60 days; financing exception; 30-day communication), Base XV (corporate decisions and shareholder
  agreements: prior authorization, tacit after 60 days), Base XVI (financial-autonomy ratio > 20 %), Base XXI
  (information within 10 business days unless a different period is fixed by reasoned decision; failure is a
  breach), Base XXII (accident reporting: immediately, or within 3 days if impossible; technical report on deaths,
  serious injuries or important damage), Base XXVI (interruptions; 36-hour notice and its urgency exceptions),
  Base XXVIII (liability by fault or risk; insurance with a portaria minimum, updated every three years), Base XXX
  (caução 5 000 000 €; use on any breach by despacho; 30-day restoration; three-yearly update; release one year
  after extinction or earlier by express determination, never before extinction), Base XXXVII (contractual fines
  ≤ 5 000 000 €; special fines ≤ 2 500 000 € or a daily penalty ≤ 5 % of that maximum, globally ≤ 2 500 000 €;
  prior cure notice; 20-day voluntary payment, then the caução), Base XXXVIII (sequestro: grounds, cure procedure,
  resumption, six-month option of the concessionaire, rescission on failure to resume or relapse), Base XXXIX
  (four causes of extinction, transfer, exclusion of discharged funds with discharge presumed after one year),
  Base XL (grantor's measures in the last two years of the term), Base XLII (redemption after 15 years with one
  year's notice; compensation = net book value + lost profits), Base XLIII (rescission by the grantor, as in
  anexo I Base XLV).
* Anexo IV (distribution concessions): Base III (term ≤ 30 years, renewal conditions and notice), Base VI
  (non-discrimination; five-year complaint register), Base X (as anexo II Base XI), Base XIII (as anexo II Base XIV
  but tacit after 30 days), Base XIV (as anexo II Base XV but tacit after 30 days), Base XV (ratio > 20 %),
  Base XXI (accident reporting).

Triaged: none.

## Modelling choices and readings
* Money is `Cents` (1 € = 100); ratios are `Rate` (milli-percent). Day periods are calendar-day counts on day
  numbers, except the 10 *dias úteis* of anexo II Base XXI n.º 2, counted with `Law.Prazos.addC` on the business
  days of an arbitrary calendar `Law.Prazos.Cal`. Year periods use `addYears` on `Law.Date`, except
  where a year or more must have run (Bases XXX, XXXIX, XLII): those end with
  `Law.Prazos.addMonths`, so from 29 February they end on 28 February.
* The release of the caução «um ano após a data de extinção» (Base XXX n.º 6) and the discharge
  presumed when, «decorrido um ano», there is no contrary declaration (Base XXXIX n.º 3) count only
  once the anniversary has passed: a silence exists only after the last day. The other reading:
  on the anniversary itself.
* «Decorridos, pelo menos, 15 anos» (Base XLII n.º 1) is time gone by and counts on the
  anniversary. The other reading: only from the day after.
* Anexo II Base XXXVIII n.º 7: that the sequestro lasts «por seis meses» is time elapsed, counted
  with `Law.Prazos.addMonths` (Código Civil, art. 279 c)), so the option arises the day after the
  last one; a Sunday or holiday does not move it. The other reading applies art. 279 e) and waits
  for the next working day.
* A tacit authorisation (Bases XI, XIV and XV of anexo II; X, XIII and XIV of anexo IV) exists only
  once the last of the consecutive days has passed. The other reading: on the last day itself.
* «por um prazo de cinco anos» (anexo IV Base VI n.º 5) includes the fifth anniversary (Código
  Civil, art. 279 c)). The other reading: the register may be discarded on that day.
* Judgment facts (gravidade, sanável, força maior, interesse público, imputabilidade, "infundadamente recusada",
  "julgue oportuno") are `Bool` inputs. IPC-updated ceilings and the portaria insurance minimum are parameters.
* Rescission (anexo I XLV, anexo II XLIII) n.º 6 is read as applying to every rescission by the grantor
  ("designadamente"); with no known creditors no creditors' notice is due.
* Base XI / Base X n.º 1 with n.os 2–3: the only lawful dispositions are the approved write-off of assets that lost
  their utility and the authorized encumbrance/transfer of immovables; a still-useful movable cannot be lawfully
  transferred at all (`useful_movable_never_valid`). This is what the text says, recorded as a reading.
* Base XLII n.º 1 "decorridos, pelo menos, 15 anos ... mediante notificação ... com, pelo menos, um ano de
  antecedência": reading A (adopted) — the takeover (one year after the notice, n.º 2) is at least 15 years after
  the start; reading B — the notice itself is sent after 15 years. They differ (`resgate_readings_differ`).

## Findings (anexo II only; the same bases in anexo I/III cite correctly, so these look like renumbering slips)
* Base XXXVIII n.º 7: «A concessionária pode optar pela rescisão da concessão [...] sendo então
  aplicável o disposto na base xliii». In anexo II Base XLIII is the rescission *by the grantor*;
  the rescission *by the concessionaire* is Base XLIV. Anexo I Base XL n.º 7 cites «base xlvi» and
  anexo III Base XXXVII n.º 7 cites «base xliii», both the concessionaire's rescission. Only the
  wrong reference is claimed. That a concessionaire that leaves a prolonged sequestro loses the
  assets without compensation and the caução (Base XLIII n.º 8) is not claimed: it is the literal
  result of the wrong number (`sequestro_exit_readings_differ`), and Base XLIV n.º 2 gives the
  compensation.
* `special_regime_readings_differ`: Base XXXVII n.º 2 of anexo II sets a special fine (≤ 2 500 000
  €) or a daily penalty for «o não cumprimento do disposto nas bases xx e xxx». In anexo II Base XX
  is operating conditions and Base XXX the caução; information is Base XXI and supervision Base
  XXXI. The alíneas of the same n.º 2 speak of «documentos ou informações», and anexo I («bases xix
  e xxxiii») and anexo III («bases xx e xxx») cite their own bases of information and supervision.
  So the numbers are wrong in anexo II, and only that is claimed. That an information breach is left
  with no daily penalty, under the general ≤ 5 000 000 € fine, is the literal result of the wrong
  numbers, which nobody would defend.
* Base XXXVIII n.os 5 and 6 both order the resumption: n.º 5 when the reasons cease, the normal
  functioning is restored «e o concedente o julgue oportuno», n.º 6 with no such condition. Anexos I
  (Base XL), III and IV (Base XXXVII) have, as n.º 5, the rule that the concessionaire bears the
  costs of the sequestro, and a single rule on the resumption, n.º 6. So anexo II states the end of
  the sequestro twice, once with the condition and once without it, and lacks the rule on the costs
  (`resumption_rules_differ_iff`). That the two numbers always contradict each other is not claimed:
  they differ only when the grantor does not deem the resumption opportune, and n.º 6 can also be
  read as a repetition of n.º 5. DL 140/2006, anexo II, Base XXXVII, already had the repetition.

## Notes (not findings)
* Anexo I XLV n.º 6 and anexo II XLIII n.º 6 cite "alínea g) do n.º 1"; n.º 1 has no alíneas (it is n.º 2 g)).
  With "designadamente" the creditors' notice applies anyway.
* Anexo II XLIII n.º 2 e) cites "n.º 8 da base xxxvii" (the IPC update of fines); the sequestro rule is
  Base XXXVIII n.º 8, which itself allows immediate rescission, and the list in n.º 2 is open, so nothing changes.
  (Anexo I XLV n.º 2 e) correctly cites Base XL n.º 8.)
* Caução and the general fine ceiling are both 5 000 000 €, but the caução is updated every three years and the
  fine ceilings every January, so the caução can fall behind (`caucao_covers_base_fine`).
* The daily penalty reaches its global ceiling after 20 days at the maximum rate (`spc_cap_in_20_days`).

## Left out
* Civil Code art. 509 itself (Base XXVIII n.º 2 only deems exclusive interest), the contractual
  terms of Base XL n.º 2, ERSE information duties (Base XXI n.os 4–6) beyond a flag.
-/

namespace Law.Acts.DL_62_2020.P035

open Law

/-- Same month and day, `k` years later. -/
def addYears (d : Date) (k : Nat) : Date := { d with y := d.y + k }

theorem addYears_key (d : Date) (k : Nat) : (addYears d k).key = d.key + 10000 * k := by
  simp [addYears, Date.key]; rw [Nat.add_mul]; omega

/-! ## Rescission by the grantor (anexo I Base XLV, anexo II Base XLIII) -/

/-- The listed causes of n.º 2 a)–i). -/
inductive Cause
  | desvio | suspensaoInjustificada | oposicaoReiterada | recusaInvestimentos | naoRetoma
  | cobrancaDolosa | dissolucaoInsolvencia | transmissaoSemAutorizacao | recusaCaucao
  deriving DecidableEq, Repr

structure RescFacts where
  /-- a listed cause of n.º 2, if any -/
  cause : Option Cause
  /-- any other serious, uncured or incurable breach (n.º 1) -/
  otherSeriousBreach : Bool
  /-- the facts are due to force majeure (n.º 3) -/
  forceMajeure : Bool
  /-- the breach is curable (n.º 4) -/
  curable : Bool
  /-- cure notice sent with a reasonable period (n.º 4) -/
  cureNoticeSent : Bool
  /-- the concessionaire cured within that period (n.º 5) -/
  cured : Bool
  /-- there are known principal creditors (n.º 6) -/
  knownCreditors : Bool
  creditorsNotified : Bool
  /-- period given to creditors, in months (n.º 6: "nunca superior a três meses") -/
  creditorsMonths : Nat
  creditorsPeriodOver : Bool
  /-- creditors proposed a solution and the grantor agreed (n.º 6) -/
  solutionAccepted : Bool
  /-- communication by registered letter with acknowledgment (n.º 5) -/
  registeredLetter : Bool

def RescFacts.ground (f : RescFacts) : Bool := f.cause.isSome || f.otherSeriousBreach

def RescFacts.creditorsOk (f : RescFacts) : Bool :=
  !f.knownCreditors || (f.creditorsNotified && decide (f.creditorsMonths ≤ 3) && f.creditorsPeriodOver
    && !f.solutionAccepted)

def RescFacts.mayRescind (f : RescFacts) : Bool :=
  f.ground && !f.forceMajeure && (!f.curable || (f.cureNoticeSent && !f.cured)) && f.creditorsOk
    && f.registeredLetter

/-- Effects of a rescission (asset transfer, compensation to the concessionaire, caução). -/
structure RescEffect where
  assetsTransferred : Bool
  compensationToConcessionaire : Bool
  caucaoLost : Bool
  grantorMayClaimDamages : Bool
  deriving DecidableEq, Repr

def grantorRescEffect : RescEffect := ⟨true, false, true, true⟩

/-- Source: DL 62/2020 [anexo] art. Base XLV (vigor 1900-01-01). Rescission by the grantor: ground (n.os 1-2), not force majeure (n.º 3), cure notice unless incurable (n.º 4), failure to cure and registered letter (n.º 5), creditors' notice ≤ 3 months (n.º 6). -/
def mayRescindI (f : RescFacts) : Bool := f.mayRescind

/-- Source: DL 62/2020 [anexo] art. Base XLV n.os 7-8 (vigor 1900-01-01). Immediate effect; free transfer of assets without compensation, loss of the caução, damages to the grantor. -/
def effectI : RescEffect := grantorRescEffect

/-- Source: DL 62/2020 [anexo2] art. Base XLIII (vigor 1900-01-01). Rescission by the grantor, same conditions as anexo I Base XLV (n.os 1-6). -/
def mayRescindII (f : RescFacts) : Bool := f.mayRescind

/-- Source: DL 62/2020 [anexo2] art. Base XLIII n.os 7-8 (vigor 1900-01-01). Immediate effect; free transfer, no compensation, loss of the caução. -/
def effectII : RescEffect := grantorRescEffect

theorem force_majeure_bars (f : RescFacts) (h : f.forceMajeure = true) : mayRescindII f = false := by
  simp [mayRescindII, RescFacts.mayRescind, h]

/-- A curable breach that was cured within the period never allows rescission. -/
theorem cured_bars (f : RescFacts) (h1 : f.curable = true) (h2 : f.cured = true) :
    mayRescindI f = false := by
  simp [mayRescindI, RescFacts.mayRescind, h1, h2]

/-- A creditors' period longer than three months makes the procedure irregular. -/
theorem creditors_period_cap (f : RescFacts) (hk : f.knownCreditors = true) (h : 3 < f.creditorsMonths) :
    mayRescindI f = false := by
  have : decide (f.creditorsMonths ≤ 3) = false := by simp; omega
  simp [mayRescindI, RescFacts.mayRescind, RescFacts.creditorsOk, hk, this]

/-! ## Rescission by the concessionaire (outside the batch, needed for the finding) -/

/-- Source: DL 62/2020 [anexo2] art. Base XLIV n.º 2 (vigor 1900-01-01). Transfer of assets with compensation of losses (investments, lost profits); caução not lost. -/
def concessionaireRescEffectII : RescEffect := ⟨true, true, false, false⟩

/-! ## Sequestro (anexo II Base XXXVIII) -/

structure SeqFacts where
  seriousBreach : Bool
  imputable : Bool
  /-- n.º 2 a)–c) situations or another serious breach -/
  situation : Bool
  /-- cure procedure of Base XLIII n.os 4-5 followed without cure (n.º 4) -/
  cureFailed : Bool
  deriving Repr

/-- Source: DL 62/2020 [anexo2] art. Base XXXVIII n.os 1-2 e 4 (vigor 1900-01-01). Grounds for sequestro, after the cure procedure of Base XLIII n.os 4-5. -/
def maySequester (f : SeqFacts) : Bool := f.seriousBreach && f.imputable && f.situation && f.cureFailed

/-- Source: DL 62/2020 [anexo2] art. Base XXXVIII n.º 5 (vigor 1900-01-01). Resumption notice due: reasons ceased, normal functioning restored and the grantor deems it opportune. -/
def resumptionDueN5 (ceased restored opportune : Bool) : Bool := ceased && restored && opportune

/-- Source: DL 62/2020 [anexo2] art. Base XXXVIII n.º 6 (vigor 1900-01-01). Resumption notice due: reasons ceased and normal functioning restored. -/
def resumptionDueN6 (ceased restored : Bool) : Bool := ceased && restored

/-- Finding: anexo II states the rule on the end of the sequestro twice. The two numbers differ
exactly when the grantor does not deem the resumption opportune; n.º 6 can also be read as a
repetition of n.º 5, so no contradiction in every case is claimed. -/
theorem resumption_rules_differ_iff :
    resumptionDueN6 true true = true ∧ resumptionDueN5 true true false = false ∧
    ∀ c r o, resumptionDueN5 c r o ≠ resumptionDueN6 c r ↔ (c && r && !o) = true := by
  refine ⟨rfl, rfl, ?_⟩
  intro c r o; cases c <;> cases r <;> cases o <;> decide

/-- Source: DL 62/2020 [anexo2] art. Base XXXVIII n.º 7 (vigor 1900-01-01). The concessionaire may
opt to rescind if the sequestro lasts six months after normal functioning was restored, once the
last day of those months has passed. -/
def concessionaireMayExit (stillSequestered : Bool) (normalRestored today : Date) : Bool :=
  stillSequestered && decide (Law.Prazos.addMonths normalRestored 6 < today)

/-- Restored on 14 January 2026: no option yet on 14 July. -/
example : [14, 15].map (fun d => concessionaireMayExit true ⟨2026, 1, 14⟩ ⟨2026, 7, d⟩) =
    [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XXXVIII n.º 7 (vigor 1900-01-01). Effect of that exit read literally ("aplicável o disposto na base xliii" = rescission by the grantor). -/
def exitEffectLiteral : RescEffect := effectII

/-- Finding: Base XXXVIII n.º 7 of anexo II cites Base XLIII, the rescission by the grantor, where
it means Base XLIV, the rescission by the concessionaire. Only the wrong reference is claimed: the
loss of the compensation and of the caução is the literal result of the wrong number. -/
theorem sequestro_exit_readings_differ :
    concessionaireMayExit true ⟨2026, 1, 14⟩ ⟨2026, 7, 15⟩ = true ∧
    exitEffectLiteral.compensationToConcessionaire = false ∧ exitEffectLiteral.caucaoLost = true ∧
    concessionaireRescEffectII.compensationToConcessionaire = true ∧
    concessionaireRescEffectII.caucaoLost = false := by decide

/-- Source: DL 62/2020 [anexo2] art. Base XXXVIII n.os 3, 8 e 9 (vigor 1900-01-01). Grantor may rescind at once if the concessionaire does not resume in time, or if serious deficiencies continue after resumption (alternatively, a new sequestro). -/
def immediateRescissionAfterSequestro (notifiedToResume resumedInTime resumed deficienciesContinue : Bool) :
    Bool :=
  (notifiedToResume && !resumedInTime) || (resumed && deficienciesContinue)

/-! ## Term, renewal, last two years, extinction, redemption -/

/-- Source: DL 62/2020 [anexo2] art. Base III (vigor 1900-01-01). Term ≤ 30 years from signature; renewal intention notified ≥ 2 years before the end. -/
def termOkII (signed termEnd : Date) : Bool := decide (termEnd ≤ addYears signed 30)

/-- Source: DL 62/2020 [anexo2] art. Base III n.º 2 (vigor 1900-01-01). Renewal notice at least two years before the end of the term. -/
def renewalNoticeOkII (notice termEnd : Date) : Bool := decide (addYears notice 2 ≤ termEnd)

/-- Source: DL 62/2020 [anexo4] art. Base III (vigor 1900-01-01). Term ≤ 30 years; renewal only if public interest and the concessionaire complied; notice ≥ 2 years before the end. -/
def renewalOkIV (signed termEnd notice : Date) (publicInterest complied : Bool) : Bool :=
  decide (termEnd ≤ addYears signed 30) && publicInterest && complied && decide (addYears notice 2 ≤ termEnd)

theorem renewal_notice_two_years (notice termEnd : Date) (h : renewalNoticeOkII notice termEnd = true) :
    notice.key + 20000 ≤ termEnd.key := by
  simp [renewalNoticeOkII] at h
  have := addYears_key notice 2
  show notice.key + 20000 ≤ termEnd.key
  have h' : (addYears notice 2).key ≤ termEnd.key := h
  omega

/-- Source: DL 62/2020 [anexo2] art. Base XL n.º 1 (vigor 1900-01-01). Grantor's transition measures are allowed only in the last two years of the term. -/
def inLastTwoYears (t termEnd : Date) : Bool := decide (termEnd ≤ addYears t 2) && decide (t ≤ termEnd)

inductive Extinction | acordo | rescisao | resgate | decursoPrazo
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo2] art. Base XXXIX n.º 3 (vigor 1900-01-01). A fund securing an obligation is excluded from the transfer once discharged; discharge is presumed one year after extinction without contrary declaration. -/
def fundExcluded (extinction t : Date) (expressDischarge contraryDeclaration : Bool) : Bool :=
  expressDischarge || (!contraryDeclaration && decide (Law.Prazos.addMonths extinction 12 < t))

/-- Extinct on 10 March 2025: nothing is presumed on 10 March 2026. -/
example : [10, 11].map (fun d => fundExcluded ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ false false) =
    [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XXXIX n.os 1-2 (vigor 1900-01-01). Every one of the four causes of extinction transfers assets, rights and obligations to the grantor. -/
def extinctionTransfersAssets (_ : Extinction) : Bool := true

/-- Source: DL 62/2020 [anexo2] art. Base XLII n.os 1-2 (vigor 1900-01-01). Redemption (reading A): public interest, takeover one year after the registered notice and at least 15 years after the start. -/
def resgateOkA (start notice : Date) (publicInterest : Bool) : Bool :=
  publicInterest && decide (Law.Prazos.addMonths start 180 ≤ Law.Prazos.addMonths notice 12)

/-- Reading B: the notice itself only after 15 years. -/
def resgateOkB (start notice : Date) (publicInterest : Bool) : Bool :=
  publicInterest && decide (Law.Prazos.addMonths start 180 ≤ notice)

/-- Fifteen years from 29 February 2020 are gone by on 28 February 2035. -/
example : [27, 28].map (fun d => resgateOkB ⟨2020, 2, 29⟩ ⟨2035, 2, d⟩ true) = [false, true] ∧
    resgateOkA ⟨2020, 2, 29⟩ ⟨2034, 2, 28⟩ true = true := by
  decide

theorem resgate_readings_differ :
    resgateOkA ⟨2020, 1, 1⟩ ⟨2034, 1, 1⟩ true = true ∧ resgateOkB ⟨2020, 1, 1⟩ ⟨2034, 1, 1⟩ true = false := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XLII n.os 4-6 (vigor 1900-01-01). Compensation = book value at redemption net of depreciation, contributions and grants (assets valued at actual state when abnormally depreciated) + lost profits. -/
def resgateCompensation (grossBook depreciation grants lostProfits : Cents) : Cents :=
  (grossBook - depreciation - grants) + lostProfits

/-! ## Assets and shares -/

structure AssetAct where
  immovable : Bool
  lostUtility : Bool
  isWriteOff : Bool
  ministerialAuth : Bool
  grantorApproved : Bool
  grantorOpposed : Bool
  daysSinceRequest : Nat

def AssetAct.valid (a : AssetAct) : Bool :=
  (a.isWriteOff && a.lostUtility &&
    (a.grantorApproved || (!a.grantorOpposed && decide (30 < a.daysSinceRequest))))
  || (!a.isWriteOff && a.immovable && a.ministerialAuth)

/-- A write-off with no reply is not authorised on the thirtieth day. -/
example : [30, 31].map (fun n => AssetAct.valid ⟨false, true, true, false, false, false, n⟩) =
    [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XI (vigor 1900-01-01). Lawful dispositions of concession assets (tacit write-off approval after 30 days, ministerial authorization for immovables); otherwise null (n.º 4). -/
def assetActValidII (a : AssetAct) : Bool := a.valid

/-- Source: DL 62/2020 [anexo4] art. Base X (vigor 1900-01-01). Same regime as anexo II Base XI. -/
def assetActValidIV (a : AssetAct) : Bool := a.valid

theorem useful_movable_never_valid (a : AssetAct) (h1 : a.immovable = false) (h2 : a.lostUtility = false) :
    assetActValidII a = false := by
  simp [assetActValidII, AssetAct.valid, h1, h2]

structure ShareAct where
  isEncumbrance : Bool
  toFinancier : Bool
  financierUndertakes : Bool
  explicitAuth : Bool
  refusedInWriting : Bool
  daysSinceRequest : Nat

def ShareAct.validWith (tacitDays : Nat) (s : ShareAct) : Bool :=
  (s.isEncumbrance && s.toFinancier && s.financierUndertakes)
  || s.explicitAuth || (!s.refusedInWriting && decide (tacitDays < s.daysSinceRequest))

/-- With no refusal, the sixty days of anexo II must have passed, and the thirty of anexo IV. -/
example : [60, 61].map (fun n => ShareAct.validWith 60 ⟨false, false, false, false, false, n⟩) =
      [false, true] ∧
    [30, 31].map (fun n => ShareAct.validWith 30 ⟨false, false, false, false, false, n⟩) =
      [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XIV n.os 2-3 (vigor 1900-01-01). Share transfer/encumbrance valid if authorized (tacitly after 60 days without written refusal) or a financing encumbrance with the financier's undertaking. -/
def shareActValidII (s : ShareAct) : Bool := s.validWith 60

/-- Source: DL 62/2020 [anexo2] art. Base XIV n.º 4 (vigor 1900-01-01). Financing encumbrance communicated within 30 days of its constitution. -/
def financingEncumbranceCommunicatedII (daysAfter : Nat) : Bool := decide (daysAfter ≤ 30)

/-- Source: DL 62/2020 [anexo4] art. Base XIII (vigor 1900-01-01). As anexo II Base XIV, tacit authorization after 30 days; communication within 30 days. -/
def shareActValidIV (s : ShareAct) : Bool := s.validWith 30

theorem share_tacit_differs :
    let s : ShareAct := ⟨false, false, false, false, false, 45⟩
    shareActValidIV s = true ∧ shareActValidII s = false := by decide

/-- Source: DL 62/2020 [anexo2] art. Base XV (vigor 1900-01-01). Corporate decisions (object, transformation, merger, split, dissolution) and shareholder agreements need prior authorization, tacit after 60 days without written refusal. -/
def corporateAuthII (explicitAuth refused : Bool) (days : Nat) : Bool :=
  explicitAuth || (!refused && decide (60 < days))

/-- Source: DL 62/2020 [anexo4] art. Base XIV (vigor 1900-01-01). Same, tacit after 30 days. -/
def corporateAuthIV (explicitAuth refused : Bool) (days : Nat) : Bool :=
  explicitAuth || (!refused && decide (30 < days))

/-- The same for corporate decisions. -/
example : [60, 61].map (corporateAuthII false false) = [false, true] ∧
    [30, 31].map (corporateAuthIV false false) = [false, true] := by
  decide

theorem corporate_IV_weaker (e r : Bool) (d : Nat) (h : corporateAuthII e r d = true) :
    corporateAuthIV e r d = true := by
  cases e <;> cases r <;> simp_all [corporateAuthII, corporateAuthIV] <;> omega

/-! ## Financial autonomy -/

/-- Financial-autonomy ratio strictly above 20 % (20000 milli-percent): equity / assets > 20 %. -/
def ratioOk (equity assets : Cents) : Bool := decide (20000 * assets < 100000 * equity)

/-- Source: DL 62/2020 [anexo2] art. Base XVI n.º 2 (vigor 1900-01-01). Year-end financial-autonomy ratio > 20 %. -/
def ratioOkII (equity assets : Cents) : Bool := ratioOk equity assets

/-- Source: DL 62/2020 [anexo4] art. Base XV n.º 2 (vigor 1900-01-01). Year-end financial-autonomy ratio > 20 %. -/
def ratioOkIV (equity assets : Cents) : Bool := ratioOk equity assets

theorem exactly_20_fails (a : Cents) : ratioOkII (a / 5 * 1) (a / 5 * 5) = false := by
  simp [ratioOkII, ratioOk]; omega

/-! ## Information, accidents, interruptions, liability -/

/-- Source: DL 62/2020 [anexo2] art. Base XXI n.º 2 (vigor 1900-01-01). Deadline (day number) for requested information: 10 business days after the request, unless the grantor fixed another period by reasoned decision. -/
def infoDeadline (C : Law.Prazos.Cal) (request : Nat) (fixed : Option Nat) : Nat :=
  match fixed with
  | some d => d
  | none => Law.Prazos.addC C.biz request 10

/-- Source: DL 62/2020 [anexo2] art. Base XXI n.º 3 (vigor 1900-01-01). Failing to answer, or answering falsely, inaccurately or incompletely, within the period is a breach of the concession contract. -/
def infoBreach (C : Law.Prazos.Cal) (request : Nat) (fixed : Option Nat) (answeredOn : Option Nat)
    (accurateComplete : Bool) : Bool :=
  match answeredOn with
  | none => true
  | some d => decide (infoDeadline C request fixed < d) || !accurateComplete

theorem info_default_at_least_10 (C : Law.Prazos.Cal) (r : Nat) : r + 10 ≤ infoDeadline C r none :=
  Law.Prazos.addC_ge _ _ _

structure Accident where
  reportedImmediately : Bool
  immediatePossible : Bool
  daysToReport : Nat
  deaths : Bool
  seriousInjuries : Bool
  importantDamage : Bool

def Accident.timely (a : Accident) : Bool :=
  a.reportedImmediately || (!a.immediatePossible && decide (a.daysToReport ≤ 3))

def Accident.reportNeeded (a : Accident) : Bool := a.deaths || a.seriousInjuries || a.importantDamage

/-- Source: DL 62/2020 [anexo2] art. Base XXII (vigor 1900-01-01). Accident reported to DGEG immediately or, if impossible, within 3 days (n.º 1); technical report if deaths, serious injuries or important damage (n.º 2). -/
def accidentDutiesII (a : Accident) : Bool × Bool := (a.timely, a.reportNeeded)

/-- Source: DL 62/2020 [anexo4] art. Base XXI (vigor 1900-01-01). Same accident-reporting duties. -/
def accidentDutiesIV (a : Accident) : Bool × Bool := (a.timely, a.reportNeeded)

/-- If immediate reporting was possible, a report on day 1 is late. -/
theorem three_days_only_if_impossible (a : Accident) (h1 : a.reportedImmediately = false)
    (h2 : a.immediatePossible = true) : (accidentDutiesII a).1 = false := by
  simp [accidentDutiesII, Accident.timely, h1, h2]

/-- Source: DL 62/2020 [anexo2] art. Base XXVI (vigor 1900-01-01). Interruption allowed for public interest, or for service needs once alternatives are exhausted; users warned ≥ 36 hours before unless urgent safety works. -/
def interruptionOk (publicInterest serviceNeed alternativesExhausted urgentSafety : Bool) (noticeHours : Nat) :
    Bool :=
  (publicInterest || (serviceNeed && alternativesExhausted)) && (urgentSafety || decide (36 ≤ noticeHours))

/-- Source: DL 62/2020 [anexo2] art. Base XXVIII (vigor 1900-01-01). Liability by fault or risk (n.os 1-2); insurance cover ≥ the portaria minimum, updated at most every three years and proved to the grantor (n.os 3-4). -/
def liabilityInsuranceOk (cover portariaMin : Cents) (yearsSinceUpdate : Nat) (proofGiven : Bool) : Bool :=
  decide (portariaMin ≤ cover) && decide (yearsSinceUpdate ≤ 3) && proofGiven

/-- Source: DL 62/2020 [anexo2] art. Base XXVIII n.os 1-2 (vigor 1900-01-01). Liable for damage caused by fault or by risk. -/
def liable (fault risk : Bool) : Bool := fault || risk

/-! ## Caução and contractual sanctions -/

/-- Source: DL 62/2020 [anexo2] art. Base XXX n.º 1 (vigor 1900-01-01). Caução of 5 000 000 € before signature. -/
def caucaoBase : Cents := 500000000

/-- Source: DL 62/2020 [anexo2] art. Base XXX n.º 4 (vigor 1900-01-01). Restoration of the full caução within 30 days of its use. -/
def caucaoRestoredInTime (useDay restoreDay : Nat) : Bool := decide (restoreDay ≤ useDay + 30)

/-- Source: DL 62/2020 [anexo2] art. Base XXX n.º 6 (vigor 1900-01-01). Release only after extinction, and either one year after it or earlier by express determination. -/
def caucaoReleasable (extinction : Option Date) (t : Date) (expressDetermination : Bool) : Bool :=
  match extinction with
  | none => false
  | some e => decide (e ≤ t) &&
      (expressDetermination || decide (Law.Prazos.addMonths e 12 < t))

/-- Extinct on 10 March 2025: the caução is still held on 10 March 2026. -/
example : [10, 11].map (fun d => caucaoReleasable (some ⟨2025, 3, 10⟩) ⟨2026, 3, d⟩ false) =
    [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XXX n.os 2-3 (vigor 1900-01-01). The grantor may draw on the caução for any breach, by ministerial despacho, without judicial decision. -/
def mayUseCaucao (breach despacho : Bool) : Bool := breach && despacho

theorem caucao_never_before_extinction (e t : Date) (x : Bool) (h : t < e) :
    caucaoReleasable (some e) t x = false := by
  have : ¬ (e ≤ t) := fun h' => absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [caucaoReleasable, this]

/-- Source: DL 62/2020 [anexo2] art. Base XXXVII n.º 1 (vigor 1900-01-01). General contractual fine ceiling 5 000 000 € (base value, updated yearly by n.º 8). -/
def fineCapGeneral : Cents := 500000000

/-- Source: DL 62/2020 [anexo2] art. Base XXXVII n.º 2 a) (vigor 1900-01-01). Special fine ceiling 2 500 000 €. -/
def fineCapSpecial : Cents := 250000000

/-- Source: DL 62/2020 [anexo2] art. Base XXXVII n.º 2 b) (vigor 1900-01-01). Daily penalty ≤ 5 % of the special maximum per day of delay, global ceiling 2 500 000 €. -/
def spcDailyMax : Cents := fineCapSpecial * 5 / 100

def spcTotal (daily : Cents) (days : Nat) : Cents := min (daily * days) fineCapSpecial

theorem spc_cap_in_20_days : spcTotal spcDailyMax 20 = fineCapSpecial ∧ spcTotal spcDailyMax 19 < fineCapSpecial := by
  decide

/-- Source: DL 62/2020 [anexo2] art. Base XXXVII n.os 1-3 (vigor 1900-01-01). Admissible fine: prior cure notice not complied with, amount within the general ceiling (or the special one for the bases of n.º 2). -/
def fineAdmissible (special : Bool) (noticeGiven curedInTime : Bool) (amount cap1 cap2 : Cents) : Bool :=
  noticeGiven && !curedInTime && decide (0 ≤ amount) && decide (amount ≤ (if special then cap2 else cap1))

/-- Source: DL 62/2020 [anexo2] art. Base XXXVII n.º 7 (vigor 1900-01-01). If not paid within 20 days of notification, the grantor may draw on the caução. -/
def mayPayFromCaucao (notifiedDay today : Nat) (paid : Bool) : Bool := !paid && decide (notifiedDay + 20 < today)

/-- Which base an obligation belongs to (anexo II numbering). -/
inductive Obligation | operatingConditions | information | caucao | supervision | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo2] art. Base XXXVII n.º 2 (vigor 1900-01-01). Literal reading: "bases xx e xxx" = operating conditions (XX) and caução (XXX). -/
def specialRegimeLiteral : Obligation → Bool
  | .operatingConditions | .caucao => true
  | _ => false

/-- Reading aligned with anexo I ("bases xix e xxxiii") and anexo III: information and supervision. -/
def specialRegimeIntended : Obligation → Bool
  | .information | .supervision => true
  | _ => false

/-- Finding: Base XXXVII n.º 2 of anexo II cites bases XX and XXX where it means XXI and XXXI. On
each of these four obligations the numbers as printed and the corrected ones give opposite answers.
The effect of the printed numbers is not claimed. -/
theorem special_regime_readings_differ :
    ∀ o, o ≠ .other → specialRegimeLiteral o ≠ specialRegimeIntended o := by
  intro o h; cases o <;> simp_all [specialRegimeLiteral, specialRegimeIntended]

/-- At base values the caução covers any single general fine (it is updated less often, so it can fall behind). -/
theorem caucao_covers_base_fine : fineCapGeneral ≤ caucaoBase ∧ fineCapGeneral + fineCapSpecial > caucaoBase := by
  decide

/-! ## Users (anexo IV Base VI) -/

/-- Source: DL 62/2020 [anexo4] art. Base VI (vigor 1900-01-01). Differential treatment only on legal/regulatory/technical criteria or ERSE-accepted contractual conditions (n.º 1); complaints kept on record for five years (n.º 5). -/
def differentiationOk (legalCriterion ersAcceptedContract : Bool) : Bool := legalCriterion || ersAcceptedContract

/-- Source: DL 62/2020 [anexo4] art. Base VI n.º 5 (vigor 1900-01-01). A complaint must still be on record at date `t`. -/
def complaintMustBeKept (filed t : Date) : Bool :=
  decide (t ≤ Law.Prazos.addMonths filed 60)

/-- A complaint of 10 March 2021 is still on record on 10 March 2026. -/
example : [10, 11].map (fun d => complaintMustBeKept ⟨2021, 3, 10⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide

end Law.Acts.DL_62_2020.P035
