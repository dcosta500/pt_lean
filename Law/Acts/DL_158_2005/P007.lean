import Law.Common

/-!
# DL 158/2005 — health-care assistance for GNR and PSP personnel (SAD), batch 007

## Articles formalized (corpo)
* art. 5-A — option of ADSE civil servants married to / in união de facto with a GNR/PSP titular to enrol as
  beneficiários extraordinários; bar on re-enrolment in ADSE save the four listed events; mandatory vs optional
  re-enrolment by enrolment date (until 2005-12-31); family members follow the option.
* art. 5-B — eligibility of beneficiários associados and the three-month period to exercise it.
* art. 6  — card: personal use, newborn use of a parent's card for the first 60 days with prior notice,
  return of the card within 30 days after loss of beneficiary status.
* art. 20 — conventions: one-year periods, automatic renewal, denúncia with ≥ 60 days' notice before the term.
* art. 22 — duties of conventioned providers; 180-day period counted from the last day of the month of the
  fact, on pain of caducidade of the payment right.
* art. 24 — 3,50 % discount on base pay and on pensions ≥ 1,5 × RMMG, n.º 3 exemption, 3,5 % contribution of
  associated beneficiaries on 79 % (pay) / 79 % × 80 % (pensions), floor of n.º 7.
* art. 25 — 30-day duty to notify family changes; 180-day period for free-choice expense documents.
* art. 29 — transitional loss of family-beneficiary status with the three grandfathering conditions; card
  return within 15 days after entry into force.
* art. 32 — which portaria regulates (n.º 1) and the six-month deadline of n.º 2.
* art. 33 — conventions concluded until 2005-10-01 stay in force until the portaria of art. 17 n.º 3.

Outside facts read from the DB this session: art. 36 (entry into force 1 October 2005), art. 3 (titulares).

## Modelling choices and notes
* Day periods are calendar days on `Date.toDays`; a period "within N days after D" is met by a date
  with `toDays ≤ D.toDays + N`. Month and year periods (5-B n.º 2, 20, 32 n.º 2) use `addMonths`: same day
  number, clamped to the last day of the target month (our convention; the act does not say).
* Judgment-laden facts (marital status, chronic illness conferring exemption, permanent incapacity) are Bool
  inputs. RMMG is a parameter. Amounts are exact (`Cents × Rate`, units of 10⁻⁵ cent); no rounding stated.
* Art. 24 n.º 3 is dead: a pension subject to the discount is ≥ 1,5 × RMMG, so after 3,5 % it is still
  ≥ 1,4475 × RMMG > RMMG (`n3_exemption_unreachable`). Harmless; note only.
* Art. 24 n.º 2 has a cliff at 1,5 × RMMG: the net pension just above it is lower than just below
  (`pension_net_cliff`). A threshold design choice, recorded as a note.
* Art. 24 n.º 7 "o montante ao qual são aplicadas as percentagens" read literally (reading A) as the gross pay /
  pension; reading B (the amount after the percentages) is also given (`assocBaseB`).
* Art. 22 n.º 2 (providers: from the last day of the month) and art. 25 n.º 4 (beneficiaries: from the date of
  the fact) count the same 180 days from different starts; deliberate, note only (`provider_period_not_shorter`).

## Findings
* Art. 5-B n.ºs 1 and 3 (wrong reference): they speak of the «beneficiários titulares da ADM» and
  of the «defesa nacional», in an act about the health care of the GNR and the PSP, whose titulares
  are the personnel of both forces (art. 3). «ADM» occurs nowhere else in the act. The text is word
  for word that of art. 5-B of DL 167/2005, the act of the ADM. It does not follow that the spouses
  of GNR and PSP titulares are excluded: art. 2 d) lists the «Beneficiários associados» among the
  beneficiaries of this act, art. 24 n.º 6 a) computes their contribution without the «suplemento
  por serviço nas forças de segurança», and n.º 8 gives it to the «entidade gestora dos SAD».
  `associado_letter_names_only_adm` only shows what the letter of n.º 1 names.
* Art. 24 n.º 7 (depends on the reading): in reading A, «o montante ao qual são aplicadas as
  percentagens» is the pension itself. The base is 63,2 % of the pension, so a pension in
  [1,5 × RMMG, RMMG / 0,632) has a base below one RMMG, lower than that of every pension under
  1,5 × RMMG, which is raised to one RMMG (`assocPension_nonmonotone_A`): higher pension, lower
  contribution. In reading B, where the amount compared is the one after the percentages, this does
  not happen: the base is never below one RMMG (`assocBaseB_floor`). The words fit A better. Art. 13
  n.º 7 of DL 167/2005 has the same text.

## Left out
* Art. 32-A (cooperation and protocols, no trigger for the 30/90-day periods).
-/

namespace Law.Acts.DL_158_2005.P007
open Law

/-- Calendar helper: add `k` months, clamping the day to the target month's length (modelling convention). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- On time: `act` is no later than `n` days after `start`. -/
def withinDays (start act : Date) (n : Nat) : Bool := act.toDays ≤ start.toDays + n

/-- Source: DL 158/2005 [corpo] art. 36 (vigor 1900-01-01). Entry into force of the act: 1 October 2005. -/
def entradaEmVigor : Date := ⟨2005, 10, 1⟩

/-! ## Art. 5-A — beneficiários extraordinários -/

/-- Source: DL 158/2005 [corpo] art. 5-A n.º 1 (vigor 2007-01-01). An ADSE titular (funcionário/agente)
who is spouse or unido de facto of a GNR/PSP SAD titular may opt for extraordinary-beneficiary status. -/
def mayOptExtraordinario (adseTitular spouseOrUniao partnerSadTitular : Bool) : Bool :=
  adseTitular && spouseOrUniao && partnerSadTitular

/-- Events of art. 5-A n.º 2 that reopen ADSE. -/
inductive ReopenEvent | divorcio | separacaoJudicial | dissolucaoUniao | perdaOuSuspensaoParceiro
  deriving DecidableEq, Repr

/-- ADSE re-enrolment status of someone who exercised the option. -/
inductive Reinscricao | proibida | obrigatoria | facultativa
  deriving DecidableEq, Repr

/-- Source: DL 158/2005 [corpo] art. 5-A n.º 2 (vigor 2007-01-01). Re-enrolment in ADSE barred unless one of
the four events occurs; n.º 3: then mandatory if enrolled (in ADSE) until 2005-12-31, optional otherwise.
Source: DL 158/2005 [corpo] art. 5-A n.º 3 (vigor 2007-01-01). -/
def reinscricaoADSE (event : Option ReopenEvent) (enrolment : Date) : Reinscricao :=
  match event with
  | none => .proibida
  | some _ => if enrolment ≤ ⟨2005, 12, 31⟩ then .obrigatoria else .facultativa

/-- Source: DL 158/2005 [corpo] art. 5-A n.º 4 (vigor 2007-01-01). ADSE family members of an opting
titular move to the GNR/PSP scheme with them (and the n.º 2 bar applies to them as well). -/
def familyMovesWithOption (memberIsAdseFamilyOfOpter opted : Bool) : Bool :=
  memberIsAdseFamilyOfOpter && opted

theorem reinscricao_never_mandatory_without_event (d : Date) :
    reinscricaoADSE none d = .proibida := rfl

/-! ## Art. 5-B — beneficiários associados -/

inductive Relacao | conjugeNaoSeparado | conjugeSobrevivo | unidoFacto | unidoFactoSobrevivo | outra
  deriving DecidableEq, Repr

/-- Which scheme the partner is a titular of (the text says ADM). -/
inductive Esquema | sadGnrPsp | adm | outro
  deriving DecidableEq, Repr

/-- Source: DL 158/2005 [corpo] art. 5-B n.º 1 (vigor 2015-05-16). Eligibility as associated beneficiary,
literal text: partner relation, partner titular of the ADM, no public employment link, not (a) titular or family
member of a public health subsystem, not (b) a former renouncer of titular status in another subsystem. -/
def associadoElegivel (rel : Relacao) (partnerScheme : Esquema) (vinculoPublico
    beneficiarioSubsistema renunciouAntes : Bool) : Bool :=
  rel != .outra && partnerScheme == .adm && !vinculoPublico && !beneficiarioSubsistema && !renunciouAntes

/-- Source: DL 158/2005 [corpo] art. 5-B n.º 2 (vigor 2015-05-16). The faculty must be exercised within three
months of the facts constituting it. -/
def associadoInTime (facto pedido : Date) : Bool := pedido ≤ addMonths facto 3

/-- **Finding.** The letter of art. 5-B n.º 1 names only the titulares of the ADM. This is a wrong
reference, not an exclusion of the spouses of GNR and PSP titulares (arts. 2 d) and 24). -/
theorem associado_letter_names_only_adm (rel : Relacao) (v b r : Bool) :
    associadoElegivel rel .sadGnrPsp v b r = false := by
  cases rel <;> simp [associadoElegivel]

theorem associado_adm_spouse_eligible :
    associadoElegivel .conjugeNaoSeparado .adm false false false = true := rfl

/-! ## Art. 6 — card -/

/-- Source: DL 158/2005 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The card may be used only by the holder,
except n.º 3: a newborn, during its first 60 days of life, through a parent's card, with prior notice to the SAD.
Source: DL 158/2005 [corpo] art. 6 n.º 3 (vigor 1900-01-01). -/
def cardUseLawful (userIsHolder newbornOfHolder priorNotice : Bool) (birth use : Date) : Bool :=
  userIsHolder || (newbornOfHolder && priorNotice && birth ≤ use && use.toDays < birth.toDays + 60)

/-- Source: DL 158/2005 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Right to use the card ends with the loss of
status; the card must be returned within 30 days. -/
def cardReturnInTime (lossOfStatus returned : Date) : Bool := withinDays lossOfStatus returned 30

/-! ## Art. 20 — convention term -/

/-- Source: DL 158/2005 [corpo] art. 20 (vigor 1900-01-01). End of the `k`-th one-year period (k ≥ 1). -/
def periodEnd (start : Date) (k : Nat) : Date := addMonths start (12 * k)

/-- Source: DL 158/2005 [corpo] art. 20 (vigor 1900-01-01). A denúncia stops renewal at a term only if
communicated at least 60 days before that term. -/
def denunciaEffectiveAt (term notice : Date) : Bool := notice.toDays + 60 ≤ term.toDays

/-- Source: DL 158/2005 [corpo] art. 20 (vigor 1900-01-01). Term at which the convention ends after a
denúncia given on `notice`: the first period end with ≥ 60 days' notice (search bounded by `fuel` periods). -/
def conventionEnd (start notice : Date) : Nat → Nat → Option Date
  | 0, _ => none
  | fuel + 1, k =>
    if denunciaEffectiveAt (periodEnd start k) notice then some (periodEnd start k)
    else conventionEnd start notice fuel (k + 1)

/-- A late denúncia (59 days before the term) only takes effect one year later. -/
example : conventionEnd ⟨2020, 1, 1⟩ ⟨2020, 11, 3⟩ 5 1 = some ⟨2022, 1, 1⟩ := by decide
example : conventionEnd ⟨2020, 1, 1⟩ ⟨2020, 11, 2⟩ 5 1 = some ⟨2021, 1, 1⟩ := by decide

/-! ## Art. 22 — providers -/

/-- Source: DL 158/2005 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The three duties (a) access for audit,
(b) quality care without discrimination, (c) accurate expense documents; compliance is the conjunction. -/
def providerDutiesMet (acessoAuditoria cuidadosQualidade documentosRigorosos : Bool) : Bool :=
  acessoAuditoria && cuidadosQualidade && documentosRigorosos

def lastDayOfMonth (t : Date) : Date := ⟨t.y, t.m, Date.daysInMonth t.y t.m⟩

/-- Source: DL 158/2005 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Providers keep the right to payment only if
the expense documents reach the SAD within 180 days counted from the last day of the month of the fact. -/
def providerPaymentRightKept (facto envio : Date) : Bool := withinDays (lastDayOfMonth facto) envio 180

/-! ## Art. 25 — duties of titulares -/

/-- Source: DL 158/2005 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Family changes affecting entitlement must be
notified to the SAD within 30 days of their occurrence. -/
def familyChangeNotifiedInTime (change notice : Date) : Bool := withinDays change notice 30

/-- Source: DL 158/2005 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Free-choice expense documents within 180
days of the fact, on pain of caducidade of the reimbursement right. -/
def reimbursementRightKept (facto envio : Date) : Bool := withinDays facto envio 180

/-- Whenever a beneficiary is in time, the provider for the same fact is in time too. -/
theorem provider_period_not_shorter (f e : Date) (hv : f.d ≤ Date.daysInMonth f.y f.m) :
    reimbursementRightKept f e = true → providerPaymentRightKept f e = true := by
  have : f.toDays ≤ (lastDayOfMonth f).toDays := by
    simp only [Date.toDays, lastDayOfMonth]
    split <;> omega
  simp [reimbursementRightKept, providerPaymentRightKept, withinDays]
  omega

/-! ## Art. 24 — discounts and contributions -/

/-- Source: DL 158/2005 [corpo] art. 24 n.º 1 (vigor 2015-05-16). Discount rate 3,50 % (milli-percent). -/
def taxaDesconto : Rate := 3500

/-- Source: DL 158/2005 [corpo] art. 24 n.º 1 (vigor 2015-05-16). Discount on the base pay of titulares (active,
reserve, pre-retirement) and extraordinary beneficiaries; n.º 9: the security-forces supplement is part of base pay.
Source: DL 158/2005 [corpo] art. 24 n.º 9 (vigor 2015-05-16). -/
def descontoRemuneracao (base suplemento : Cents) : Int := scaled (base + suplemento) taxaDesconto

/-- Source: DL 158/2005 [corpo] art. 24 n.º 2 (vigor 2015-05-16). A pension is subject to the discount iff it is
≥ 1,5 × RMMG. -/
def pensaoSujeita (pensao rmmg : Cents) : Bool := 3 * rmmg ≤ 2 * pensao

/-- Source: DL 158/2005 [corpo] art. 24 n.º 2 (vigor 2015-05-16). Pension discount (10⁻⁵ cent), with the n.º 3
exemption when the discounted pension would fall below RMMG.
Source: DL 158/2005 [corpo] art. 24 n.º 3 (vigor 2015-05-16). -/
def descontoPensao (pensao rmmg : Cents) : Int :=
  if !pensaoSujeita pensao rmmg then 0
  else if pensao * 100000 - scaled pensao taxaDesconto < rmmg * 100000 then 0
  else scaled pensao taxaDesconto

/-- Net pension in 10⁻⁵ cent. -/
def pensaoLiquida (pensao rmmg : Cents) : Int := pensao * 100000 - descontoPensao pensao rmmg

/-- Note: the n.º 3 exemption can never apply to a pension that n.º 2 subjects to the discount. -/
theorem n3_exemption_unreachable (p r : Int) (hr : 0 ≤ r) (h : pensaoSujeita p r = true) :
    ¬ (p * 100000 - scaled p taxaDesconto < r * 100000) := by
  simp [pensaoSujeita, scaled, taxaDesconto] at h ⊢
  simp only [Cents, Rate] at *
  omega

/-- Note: cliff at 1,5 × RMMG (RMMG = 2k cents, k ≥ 10): one cent more of pension, less net pension. -/
theorem pension_net_cliff (k : Int) (hk : 10 ≤ k) :
    pensaoLiquida (3 * k) (2 * k) < pensaoLiquida (3 * k - 1) (2 * k) := by
  have h1 : pensaoSujeita (3 * k) (2 * k) = true := by
    simp only [pensaoSujeita, decide_eq_true_eq, Cents] at *; omega
  have h2 : pensaoSujeita (3 * k - 1) (2 * k) = false := by
    simp only [pensaoSujeita, decide_eq_false_iff_not, Cents] at *; omega
  have h3 : ¬ (3 * k * 100000 - scaled (3 * k) taxaDesconto < 2 * k * 100000) := by
    simp only [scaled, taxaDesconto]; omega
  simp only [pensaoLiquida, descontoPensao, h1, h2, h3, Bool.not_true, Bool.not_false]
  simp only [scaled, taxaDesconto]
  simp
  omega

/-- Source: DL 158/2005 [corpo] art. 24 n.º 4 (vigor 2015-05-16). Contribution rate of associated beneficiaries,
3,5 %; n.º 5 same rate for surviving associated beneficiaries on their own survivor pension.
Source: DL 158/2005 [corpo] art. 24 n.º 5 (vigor 2015-05-16). -/
def taxaContribAssociado : Rate := 3500

/-- Incidence source for n.º 6: titular's base pay (without the supplement) or a pension. -/
inductive Incidencia | remuneracao | pensao
  deriving DecidableEq, Repr

/-- Source: DL 158/2005 [corpo] art. 24 n.º 6 (vigor 2015-05-16). Computed base ×10⁴: a) 79 % of base pay
excluding the supplement; b) 79 % of 80 % (= 63,2 %) of the pension. -/
def assocComputed (inc : Incidencia) (montante : Cents) : Int :=
  match inc with
  | .remuneracao => montante * 7900
  | .pensao => montante * 6320

/-- Source: DL 158/2005 [corpo] art. 24 n.º 7 (vigor 2015-05-16). Reading A (literal): if the amount to which the
percentages are applied (gross pay/pension) is below 1,5 × RMMG, the base is one RMMG. Result ×10⁴. -/
def assocBaseA (inc : Incidencia) (montante rmmg : Cents) : Int :=
  if 2 * montante < 3 * rmmg then rmmg * 10000 else assocComputed inc montante

/-- Source: DL 158/2005 [corpo] art. 24 n.º 7 (vigor 2015-05-16). Reading B: the test is on the computed amount. -/
def assocBaseB (inc : Incidencia) (montante rmmg : Cents) : Int :=
  if 2 * assocComputed inc montante < 3 * (rmmg * 10000) then rmmg * 10000 else assocComputed inc montante

/-- Source: DL 158/2005 [corpo] art. 24 n.º 4 (vigor 2015-05-16). Monthly contribution (units 10⁻⁹ cent),
reading A. -/
def contribAssociado (inc : Incidencia) (montante rmmg : Cents) : Int :=
  assocBaseA inc montante rmmg * taxaContribAssociado

/-- **Finding, only under reading A.** A pension in [1,5 R, R/0,632) gets a base lower than every
pension below 1,5 R. Under reading B the base is never below R (`assocBaseB_floor`). -/
theorem assocPension_nonmonotone_A (x y r : Int) (hy : 2 * y < 3 * r)
    (hx : 3 * r ≤ 2 * x) (hx2 : 6320 * x < 10000 * r) :
    assocBaseA .pensao x r < assocBaseA .pensao y r := by
  unfold assocBaseA
  rw [if_neg (show ¬ (2 * x < 3 * r) by omega), if_pos hy]
  simp only [assocComputed]
  omega

/-- Reading B never puts the base below one RMMG and is non-decreasing in the amount. -/
theorem assocBaseB_floor (inc : Incidencia) (x r : Int) (hr : 0 ≤ r) :
    r * 10000 ≤ assocBaseB inc x r := by
  cases inc <;> simp [assocBaseB, assocComputed] <;> split <;> omega

theorem assocBaseB_mono (inc : Incidencia) (x y r : Int) (hr : 0 ≤ r) (h : x ≤ y) :
    assocBaseB inc x r ≤ assocBaseB inc y r := by
  cases inc <;> simp [assocBaseB, assocComputed] <;> split <;> split <;> omega

/-! ## Art. 29 — transitional loss of status -/

/-- Source: DL 158/2005 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Existing family beneficiaries not meeting the
art. 5 conditions lose status, unless (n.º 2) at entry into force they were over 65, had a chronic illness
conferring exemption from taxas moderadoras, or were permanently incapacitated.
Source: DL 158/2005 [corpo] art. 29 n.º 2 (vigor 1900-01-01). -/
def keepsFamilyStatus (meetsArt5 : Bool) (ageAtEntry : Nat) (doencaCronicaIsenta incapacidadePermanente : Bool) :
    Bool :=
  meetsArt5 || 65 < ageAtEntry || doencaCronicaIsenta || incapacidadePermanente

/-- Source: DL 158/2005 [corpo] art. 29 n.º 3 (vigor 1900-01-01). Card return within 15 days after entry into
force (rights cease immediately). -/
def transitionalCardReturnInTime (returned : Date) : Bool := withinDays entradaEmVigor returned 15

theorem age_65_exactly_not_enough : keepsFamilyStatus false 65 false false = false := rfl

/-! ## Art. 32 — regulation -/

inductive Portaria | miniAdministracaoInterna | conjuntaAIFinancasAP
  deriving DecidableEq, Repr

/-- Source: DL 158/2005 [corpo] art. 32 n.º 1 (vigor 2024-11-04). Portaria of the internal-administration minister
when specifically referred to or purely internal GNR/PSP organisation; joint portaria otherwise. -/
def regulatingPortaria (specificallyReferred internalOrganisationOnly : Bool) : Portaria :=
  if specificallyReferred || internalOrganisationOnly then .miniAdministracaoInterna else .conjuntaAIFinancasAP

/-- Source: DL 158/2005 [corpo] art. 32 n.º 2 (vigor 2024-11-04). Regulations of art. 15 n.º 1 and art. 17 n.º 3
are due within six months of entry into force. -/
def regulationDeadline : Date := addMonths entradaEmVigor 6

example : regulationDeadline = ⟨2006, 4, 1⟩ := by decide

/-! ## Art. 33 — transitional conventions -/

/-- Source: DL 158/2005 [corpo] art. 33 (vigor 1900-01-01). A convention concluded until 2005-10-01 stays in force
until the portaria of art. 17 n.º 3 is published. -/
def oldConventionInForce (concluded : Date) (portariaPublished : Option Date) (today : Date) : Bool :=
  concluded ≤ ⟨2005, 10, 1⟩ &&
    match portariaPublished with
    | none => true
    | some p => today < p

end Law.Acts.DL_158_2005.P007
