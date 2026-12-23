import Law.Common
import Law.Prazos.Counting

/-!
# Varios — batch 1900

## Articles formalized
* Portaria 145/2017 [corpo] arts. 18, 19, 20 (e-GAR transition: old waste-transport guides until
  2017-12-31, conditional survival of the revoked Portarias, entry into force 30 days after publication).
* Portaria 287/2017 [decreto] arts. 5, 7-B, 7-C, 7-D, 8, 10 (cartão de cidadão: validity periods,
  electronic certificate activation, electronic address change, new PIN/PUK, electronic cancellation,
  the 1 € owed by the IRN to the AMA).
* Portaria 207-A/2017 [decreto] arts. 10, 14, 15, 17 (aid for distillation alcohol: eligibility,
  application and amendment windows, payment order and deadlines, controls).
* Portaria 291/2017 [corpo] arts. 1, 3, 6, 7 (cartão de cidadão fees, urgent-delivery deadlines and the
  fee fallback on failure, 10 % electronic-renewal reduction, free acts and exemptions).
* Portaria 328/2018 [corpo] arts. 3, 4, 5, 5-A, 7, 8, 8-A (Tech Visa: company criteria and obligations,
  worker eligibility, procedure deadlines, certification period and renewal).

Nothing triaged.

## Modelling choices and readings
* Money in cents, percentages in `Rate` (milli-percent) or in plain integer ratios; alcohol strength in
  hundredths of % vol (92 % vol = `9200`).
* "Dias úteis" are modelled by `addWorkdays` on a day index whose weekday is `(n + 2) % 7`
  (0 = Monday, the convention of `Law.Date.weekday`); public holidays are ignored, which can only make
  a working-day deadline earlier than the real one (so lower bounds proved here are conservative).
  Elsewhere working days elapsed are a caller input.
* Month and year periods use `addMonths` / `addYears` (same day, clamped to the month's last day).
  Notices are counted back from the act (`mesesAntes`, in `renovacaoTempestiva`): the last day is
  the corresponding one, or the end of that month.
* Portaria 145/2017 art. 20: publication date 2017-04-26 (from the DB header), so entry into force
  2017-05-26.
* Portaria 287/2017 art. 5: the age is the age at issue; n.º 3 is the minimum of the residence-card date
  and the n.º 1/2 cap. Art. 5 n.º 4 refers to "n.º 2 artigo 7.º"; in the DB that art. 7 is shown as
  revoked (vigor 2024-04-02), so n.º 4 is kept as a `Bool` input (note below).
* Portaria 287/2017 art. 10 n.º 2 "redução igual ou superior a 50 % da taxa aplicável" is tested as
  `pago * 2 ≤ taxaAplicavel`. Whether the partial exemption of Portaria 291/2017 art. 7 n.º 3 is an
  "isenção" (no AMA amount) or a "redução" (50 % test) is not settled by the text: both readings are
  given (`amaDevido_leituras_divergem`).
* Portaria 291/2017 art. 3 n.º 2: on a missed urgent or IRN-counter deadline the fee falls to the
  normal-delivery fee of the same place (urgent PT → a)/b), urgent abroad → e)/f), IRN counter → a)/b)).
  Art. 6 n.º 2 and art. 7 n.º 6 are keyed on the *requested* delivery being normal.
* Portaria 207-A/2017 art. 10 n.º 2 "quebra mínima de 1,5 %": the applied loss is the larger of the
  actual loss and 1,5 %. Art. 17 n.º 1 tolerance: a measured strength ≥ 91,8 % vol is accepted.
* Portaria 328/2018 art. 4 n.º 1 b): the share is programme workers over the ERSS total; "maioritariamente"
  in the interior (n.º 2) = more than half of the staff in interior establishments. "Vencimento anual
  mínimo equivalente a 2,5 vezes o IAS" is read literally (annual pay ≥ 2,5 × IAS); IAS is a parameter.
* Judgment facts ("legalmente constituídas", "competências técnicas especializadas", "domínio da língua
  ... adequado", "qualificações compatíveis", "reconhecida urgência") are `Bool` inputs.

## Theorems
* `art19b_limitada_pela_faculdade` (Portaria 145/2017 art. 19 b) bounded through art. 18 n.º 1).
* `menor25_taxa_validade_curta` (Portaria 287/2017 art. 5 n.º 2 × Portaria 291/2017 art. 1),
  `validadeResidente_le_cap`.
* `pinPuk_representante_menor_inalcancavel` (Portaria 287/2017 art. 7-D n.º 1 b) vs c)).
* `sobretaxa_validade_3eur`, `sobretaxa_urgente`, `insuficiente_paga_so_sobretaxa`,
  `incumprimento_igual_normal`, `renovacaoEletronica_mantem_ama`, `amaDevido_leituras_divergem`.
* `tolerancia_tav`, `rateio_le_pedido`.
* `limite_techvisa_interior`, `isced_abaixo5_inelegivel`.
* `transferidos_periodo_leituras_divergem` (finding 1), `renovacao_um_mes_insuficiente` (finding 2).

## Findings
1. Portaria 328/2018 art. 5-A a): «por um período mínimo de 3 a 12 meses ininterruptos como gestor ou
   especialista, ou de três a seis meses ininterruptos como estagiário». A minimum stated as a range does
   not fix the threshold: a worker with 6 months qualifies if the minimum is 3 and not if it is 12
   (`transferidos_periodo_leituras_divergem`). The same wording appears in Lei 23/2007 art. 124-B
   (read in this session), so the parent law does not resolve it.
2. Portaria 328/2018 art. 8-A n.º 2: «O pedido de renovação deve ser efetuado com antecedência mínima de
   um mês para garantir que não há interrupção na certificação». Art. 7 n.º 6 gives IAPMEI up to 25 working
   days from submission to decide a renewal; 25 working days always span at least 33 calendar days, more
   than any month, so a request filed one month ahead does not guarantee a decision before expiry
   (`renovacao_um_mes_insuficiente`). Depends on reading that the certification lapses at the end of
   the five years (art. 8 n.º 1) unless renewal is decided.

## Notes (not findings)
* Portaria 145/2017 arts. 18–19 are spent since 2017-12-31; art. 19 b) has no end date of its own but the
  faculty it depends on ends on 2017-12-31 (art. 18 n.º 1).
* Portaria 287/2017 art. 7-D n.º 1 c) mentions a representative of a holder under 16, but b) requires the
  holder to be 16 or older, so that branch is dead (harmless; the maior acompanhado branch remains).
* Portaria 287/2017 art. 5 n.º 4 cross-refers to art. 7 n.º 2, shown as revoked in the DB.
* Portaria 291/2017 art. 3 n.º 2 lists the e)/f) (abroad) fees also as fallback for the IRN-counter
  deliveries i)/j); only a)/b) can match a domestic counter pick-up.
* Portaria 291/2017 art. 7 n.º 6: a newborn's card is free only with normal delivery; urgent delivery pays
  the full urgent fee (no partial rule like art. 7 n.º 3).
* Portaria 328/2018 art. 3: the DB text has no "1 -" before the list and alínea k) reads only
  "[Anterior alínea h).]" (its content is missing; kept as a `Bool` input).

## Left out
Numbers that no definition cites: forms, contents of documents and exchange of information.
* Portaria 287/2017: 7-B n.ºs 6, 7 and 10; 7-C n.ºs 3, 4, 7 and 8; 7-D n.º 2; 8 n.ºs 1, 7 and 8; 10
  n.º 3.
* Portaria 207-A/2017: 14 n.ºs 1 and 5; 17 n.ºs 2 and 4. Repealed: 14 n.º 4 and 17 n.º 5.
* Portaria 291/2017: 6 n.º 1 (repealed).
* Portaria 328/2018: 3 n.º 2; 7 n.ºs 1 to 4, 7, 8 and 10; 8 n.º 2.
-/

namespace Law.Acts.Varios.P1900

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `k` years later, clamped (29 February → 28 February). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Day index `n` (as `Date.toDays`) is a weekday (Mon–Fri). Holidays ignored. -/
def isWorkday (n : Nat) : Bool := (n + 2) % 7 < 5

/-- First weekday strictly after day `n`. -/
def nextWorkday (n : Nat) : Nat :=
  if isWorkday (n + 1) then n + 1 else if isWorkday (n + 2) then n + 2 else n + 3

/-- The day on which a period of `k` working days counted from day `n` ends. -/
def addWorkdays : Nat → Nat → Nat
  | n, 0 => n
  | n, k + 1 => addWorkdays (nextWorkday n) k

theorem nextWorkday_shift (n : Nat) : nextWorkday (n + 7) = nextWorkday n + 7 := by
  have h1 : isWorkday (n + 7 + 1) = isWorkday (n + 1) := by
    simp only [isWorkday]; rw [show (n + 7 + 1 + 2) % 7 = (n + 1 + 2) % 7 by omega]
  have h2 : isWorkday (n + 7 + 2) = isWorkday (n + 2) := by
    simp only [isWorkday]; rw [show (n + 7 + 2 + 2) % 7 = (n + 2 + 2) % 7 by omega]
  unfold nextWorkday; rw [h1, h2]; split <;> (try split) <;> omega

theorem addWorkdays_shift (k : Nat) : ∀ n, addWorkdays (n + 7) k = addWorkdays n k + 7 := by
  induction k with
  | zero => intro n; rfl
  | succ k ih => intro n; simp only [addWorkdays]; rw [nextWorkday_shift, ih]

theorem addWorkdays_shiftMul (k r : Nat) : ∀ q, addWorkdays (r + 7 * q) k = addWorkdays r k + 7 * q := by
  intro q
  induction q with
  | zero => rfl
  | succ q ih =>
    have : r + 7 * (q + 1) = (r + 7 * q) + 7 := by omega
    rw [this, addWorkdays_shift, ih]; omega

/-- 25 working days always end at least 33 calendar days after the start. -/
theorem addWorkdays25_ge (n : Nat) : n + 33 ≤ addWorkdays n 25 := by
  have base : ∀ r, r < 7 → r + 33 ≤ addWorkdays r 25 := by decide +kernel
  have h := addWorkdays_shiftMul 25 (n % 7) (n / 7)
  have hn : n % 7 + 7 * (n / 7) = n := Nat.mod_add_div n 7
  rw [hn] at h
  have := base (n % 7) (Nat.mod_lt _ (by decide))
  omega

/-! ## Portaria 145/2017 — e-GAR transition -/

/-- Source: Portaria 145/2017 [corpo] art. 20 (vigor 1900-01-01). Entry into force 30 days after publication (DR n.º 81/2017 of 2017-04-26). -/
def p145_entradaVigor : Date := Date.addDays ⟨2017, 4, 26⟩ 30

example : p145_entradaVigor = ⟨2017, 5, 26⟩ := by decide

/-- Source: Portaria 145/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Last day on which the paper guide models of Portarias 335/97 and 417/2008 may be used. -/
def p145_limiteGuiasAntigas : Date := ⟨2017, 12, 31⟩

/-- Source: Portaria 145/2017 [corpo] art. 18 n.ºs 1-2 (vigor 1900-01-01). May the old guide models be used on `d`? Only until 2017-12-31, and not by someone who opted for e-GAR unless the platform cannot work (art. 12 n.º 3). -/
def p145_modeloAntigoPermitido (d : Date) (optouEGAR plataformaIndisponivel : Bool) : Bool :=
  decide (d ≤ p145_limiteGuiasAntigas) && (!optouEGAR || plataformaIndisponivel)

/-- Source: Portaria 145/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). From 2018-01-01 the e-GAR is mandatory. -/
def p145_eGARObrigatoria (d : Date) : Bool := decide (p145_limiteGuiasAntigas < d)

/-- Source: Portaria 145/2017 [corpo] art. 19 n.º 1 a) (vigor 1900-01-01). Arts. 6, 7 and the annex of Portaria 335/97 stay in force on `d` only until 2017-12-31 and only for an interested party using the art. 18 n.º 1 faculty. -/
def p145_p335Sobrevive (d : Date) (usaFaculdade : Bool) : Bool :=
  usaFaculdade && decide (d ≤ p145_limiteGuiasAntigas)

/-- Source: Portaria 145/2017 [corpo] art. 19 n.º 1 b) (vigor 1900-01-01). Portaria 417/2008 is not revoked for an interested party who exercises the art. 18 n.º 1 faculty; the faculty itself exists only while `p145_modeloAntigoPermitido`. -/
def p145_p417Sobrevive (d : Date) (optouEGAR plataformaIndisponivel exerce : Bool) : Bool :=
  exerce && p145_modeloAntigoPermitido d optouEGAR plataformaIndisponivel

/-- Art. 19 b) has no date of its own, but survival of Portaria 417/2008 ends with the faculty on 2017-12-31. -/
theorem art19b_limitada_pela_faculdade (d : Date) (o p e : Bool)
    (h : p145_p417Sobrevive d o p e = true) : d ≤ p145_limiteGuiasAntigas := by
  simp only [p145_p417Sobrevive, p145_modeloAntigoPermitido, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2.1

/-! ## Portaria 287/2017 — cartão de cidadão -/

/-- Source: Portaria 287/2017 [decreto] art. 5 n.ºs 1-2 (vigor 1900-01-01). Validity in years: 10, or 5 for a holder who has not completed 25 years. -/
def validadeAnos (idade : Nat) : Nat := if idade < 25 then 5 else 10

/-- Source: Portaria 287/2017 [decreto] art. 5 n.ºs 1-2 (vigor 1900-01-01). Validity end date of a card issued on `emissao`. -/
def fimValidade (emissao : Date) (idade : Nat) : Date := addYears emissao (validadeAnos idade)

/-- Source: Portaria 287/2017 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Card issued under Lei 7/2007 art. 3 n.º 2: validity of the residence card, capped by the n.º 1/2 period. -/
def fimValidadeResidente (emissao fimCartaoResidencia : Date) (idade : Nat) : Date :=
  if fimCartaoResidencia ≤ fimValidade emissao idade then fimCartaoResidencia else fimValidade emissao idade

/-- Source: Portaria 287/2017 [decreto] art. 5 n.º 4 (vigor 1900-01-01). In the art. 7 n.º 2 case the new card keeps the renewed card's validity date. -/
def fimValidadeGeral (emissao : Date) (idade : Nat) (casoArt7n2 : Bool) (fimCartaoRenovado : Date)
    (residente : Option Date) : Date :=
  if casoArt7n2 then fimCartaoRenovado
  else match residente with
    | some r => fimValidadeResidente emissao r idade
    | none => fimValidade emissao idade

theorem validadeResidente_le_cap (e r : Date) (i : Nat) :
    fimValidadeResidente e r i ≤ fimValidade e i := by
  unfold fimValidadeResidente
  split
  · assumption
  · exact Nat.le_refl _

/-- Source: Portaria 287/2017 [decreto] art. 7-B n.º 1 (vigor 2022-12-31). Electronic activation is available for the authentication certificate of a card sent to the holder's address, or for the qualified-signature certificate, with prior consent. -/
def ativacaoEletronicaPossivel (certAutenticacao enviadoMorada certAssinatura consentimento : Bool) : Bool :=
  consentimento && ((certAutenticacao && enviadoMorada) || certAssinatura)

/-- Source: Portaria 287/2017 [decreto] art. 7-B n.ºs 2-5 (vigor 2022-12-31). The activation succeeds only if the card is checked valid and authentic, one extra identification datum matches, and the live biometric check passes. -/
def ativacaoConcluida (cartaoValidoAutentico dadoAdicionalConfere biometriaConfere : Bool) : Bool :=
  cartaoValidoAutentico && dadoAdicionalConfere && biometriaConfere

/-- Source: Portaria 287/2017 [decreto] art. 7-B n.º 9 (vigor 2022-12-31). Activation data are kept for seven years after the certificate's validity ends. -/
def conservacaoAtivacaoAte (fimCertificado : Date) : Date := addYears fimCertificado 7

/-- Source: Portaria 287/2017 [decreto] art. 7-B n.º 8 (vigor 2022-12-31). Face and card images are deleted daily after the procedure ends: they may be held only on the conclusion day. -/
def imagensPodemExistir (conclusao d : Date) : Bool := decide (d ≤ conclusao)

/-- Who must authenticate: the holder, or a representative if the holder is under 16 or is a maior acompanhado needing representation. -/
def precisaRepresentante (idade : Nat) (maiorAcompanhadoRepresentado : Bool) : Bool :=
  decide (idade < 16) || maiorAcompanhadoRepresentado

/-- Source: Portaria 287/2017 [decreto] art. 7-C n.º 1 (vigor 2022-12-31). Electronic address change: valid card and secure authentication (CC or CMD) by the holder or, where representation is needed, by the representative. -/
def alteracaoMoradaAdmissivel (cartaoValido : Bool) (idade : Nat) (maiorAcompanhadoRepresentado
    titularAutenticado representanteAutenticado : Bool) : Bool :=
  cartaoValido &&
    (if precisaRepresentante idade maiorAcompanhadoRepresentado then representanteAutenticado
     else titularAutenticado)

/-- Source: Portaria 287/2017 [decreto] art. 7-C n.º 2 (vigor 2022-12-31). Video-call recordings are kept for 3 years. -/
def conservacaoGravacaoAte (sessao : Date) : Date := addYears sessao 3

/-- Source: Portaria 287/2017 [decreto] art. 7-C n.ºs 5-6 (vigor 2022-12-31). The video session must be interrupted if image or sound capture is switched off or technical conditions fail. -/
def sessaoInterrompida (captacaoDesativada condicoesTecnicasFalham : Bool) : Bool :=
  captacaoDesativada || condicoesTecnicasFalham

/-- Source: Portaria 287/2017 [decreto] art. 7-C n.º 9 (vigor 2022-12-31). The address changes only if the code is confirmed within 90 consecutive days of being sent; otherwise the process is extinguished. -/
def moradaAlterada (diasAteConfirmacao : Option Nat) : Bool :=
  match diasAteConfirmacao with
  | some d => decide (d ≤ 90)
  | none => false

/-- Source: Portaria 287/2017 [decreto] art. 7-D n.º 1 a) (vigor 2022-12-31). Cards issued after this date qualify for electronic PIN/PUK requests. -/
def pinPukEmitidoApos : Date := ⟨2018, 4, 16⟩

/-- Source: Portaria 287/2017 [decreto] art. 7-D n.º 1 (vigor 2022-12-31). New PIN/PUK online or by phone: valid card issued after 2018-04-16, holder aged 16 or more, secure CMD authentication plus document number by the holder or, where representation is needed, by the representative. -/
def pinPukAdmissivel (cartaoValido : Bool) (emissao : Date) (idade : Nat)
    (maiorAcompanhadoRepresentado titularAutenticado representanteAutenticado : Bool) : Bool :=
  cartaoValido && decide (pinPukEmitidoApos < emissao) && decide (16 ≤ idade) &&
    (if precisaRepresentante idade maiorAcompanhadoRepresentado then representanteAutenticado
     else titularAutenticado)

/-- The "menor de 16 anos" branch of art. 7-D n.º 1 c) is unreachable: b) already requires 16 years. -/
theorem pinPuk_representante_menor_inalcancavel (v : Bool) (e : Date) (i : Nat) (t r : Bool)
    (h : i < 16) : pinPukAdmissivel v e i false t r = false := by
  have : decide (16 ≤ i) = false := by simp; omega
  simp [pinPukAdmissivel, this]

/-- Source: Portaria 287/2017 [decreto] art. 8 n.ºs 2-3 (vigor 2022-12-31). Cancellation by the holder: CMD plus document number or cancellation code; or card number plus cancellation code, completed only after confirmation by SMS or e-mail. -/
def cancelamentoTitular (cmd numeroDoc codigoCancelamento numeroCartao confirmacaoSmsEmail : Bool) : Bool :=
  (cmd && (numeroDoc || codigoCancelamento)) ||
    (numeroCartao && codigoCancelamento && confirmacaoSmsEmail)

/-- Source: Portaria 287/2017 [decreto] art. 8 n.ºs 4-6 (vigor 2022-12-31). For a holder under 16 or a represented maior acompanhado: the representative authenticates with CC or CMD and enters card number and cancellation code. -/
def cancelamentoRepresentante (autenticacaoCCouCMD numeroCartao codigoCancelamento : Bool) : Bool :=
  autenticacaoCCouCMD && numeroCartao && codigoCancelamento

/-- Source: Portaria 287/2017 [decreto] art. 8 n.ºs 2-6 (vigor 2022-12-31). Whether an electronic cancellation request is complete. -/
def cancelamentoAdmissivel (idade : Nat) (maiorAcompanhadoRepresentado cmd numeroDoc codigo numeroCartao
    confirmacao autenticacaoRep : Bool) : Bool :=
  if precisaRepresentante idade maiorAcompanhadoRepresentado then
    cancelamentoRepresentante autenticacaoRep numeroCartao codigo
  else cancelamentoTitular cmd numeroDoc codigo numeroCartao confirmacao

/-- Source: Portaria 287/2017 [decreto] art. 10 n.ºs 1-2 (vigor 1900-01-01). Amount owed by the IRN to the AMA per card: 1 €, unless free, exempt, reduced by 50 % or more, or with a Braille PIN letter. -/
def amaDevido (taxaAplicavel pago : Cents) (gratuito isento braille : Bool) : Cents :=
  if gratuito || isento || braille || pago * 2 ≤ taxaAplicavel then 0 else 100

/-! ## Portaria 291/2017 — cartão de cidadão fees -/

inductive Entrega
  | normalPT | urgentePT | normalEstrangeiro | urgenteEstrangeiro | balcaoIRN
  deriving DecidableEq, Repr

/-- Source: Portaria 291/2017 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Fee for issue or renewal by delivery mode and validity (over 5 years or not). -/
def taxaArt1 : Entrega → (validadeSuperior5 : Bool) → Cents
  | .normalPT, false => 1500
  | .normalPT, true => 1800
  | .urgentePT, false => 3000
  | .urgentePT, true => 3300
  | .normalEstrangeiro, false => 2000
  | .normalEstrangeiro, true => 2300
  | .urgenteEstrangeiro, false => 4500
  | .urgenteEstrangeiro, true => 4800
  | .balcaoIRN, false => 5000
  | .balcaoIRN, true => 5300

/-- Source: Portaria 291/2017 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Fee for the provisional card. -/
def taxaProvisorio : Cents := 7000

/-- Source: Portaria 291/2017 [corpo] art. 7 n.º 1 (vigor 2023-06-02). Provisional card fee: free when caused by the services. -/
def taxaProvisorioDevida (motivoImputavelServicos : Bool) : Cents :=
  if motivoImputavelServicos then 0 else taxaProvisorio

def Entrega.normal : Entrega → Bool
  | .normalPT | .normalEstrangeiro => true
  | _ => false

/-- Source: Portaria 291/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The normal-delivery mode whose fee applies when an urgent or IRN-counter deadline is missed (also the scope of the art. 7 n.º 3 exemption). -/
def Entrega.base : Entrega → Entrega
  | .urgenteEstrangeiro => .normalEstrangeiro
  | .normalEstrangeiro => .normalEstrangeiro
  | _ => .normalPT

inductive Residencia
  | continente | madeiraOuAcoresA | acoresB | europa | restoMundo
  deriving DecidableEq, Repr

/-- Source: Portaria 291/2017 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Maximum days for delivering the activation letter under urgent delivery, by residence (A = São Miguel, Terceira, Faial, Pico, Santa Maria; B = Graciosa, Corvo, São Jorge, Flores). -/
def prazoUrgente : Residencia → Nat
  | .continente => 3
  | .madeiraOuAcoresA => 4
  | .acoresB => 5
  | .europa => 5
  | .restoMundo => 7

/-- Source: Portaria 291/2017 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Whether the urgent deadline was met. -/
def prazoUrgenteCumprido (r : Residencia) (dias : Nat) : Bool := decide (dias ≤ prazoUrgente r)

/-- Source: Portaria 291/2017 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Fee due after the deadline check: a missed urgent or IRN-counter deadline leaves only the normal-delivery fee. -/
def taxaAposPrazo (e : Entrega) (v prazoCumprido : Bool) : Cents :=
  if e.normal || prazoCumprido then taxaArt1 e v else taxaArt1 e.base v

/-- A request for issue or renewal of the card. -/
structure Pedido where
  entrega : Entrega
  validadeSuperior5 : Bool
  /-- Art. 3: urgent / counter deadline met (irrelevant for normal delivery). -/
  prazoCumprido : Bool
  /-- Art. 6 n.º 2: renewal promoted electronically. -/
  renovacaoEletronica : Bool
  /-- Art. 7 n.º 2: economic insufficiency proved by one of the means a)-c). -/
  insuficienciaEconomica : Bool
  /-- Art. 7 n.º 6: issue requested up to one year after birth. -/
  ateUmAnoAposNascimento : Bool

/-- Source: Portaria 291/2017 [corpo] art. 6 n.º 2 (vigor 2023-06-02). Electronic renewal with normal delivery: fee reduced by 10 % (exact in cents for every art. 1 fee). -/
def reducaoEletronica (taxa : Cents) : Cents := taxa * 9 / 10

/-- Source: Portaria 291/2017 [corpo] art. 7 n.ºs 2, 3, 6 (vigor 2023-06-02). Fee finally due: insufficiency exempts the normal fee (urgent and counter requests pay only the surcharge); a newborn's card with normal delivery is free; otherwise art. 6 n.º 2 and art. 3 n.º 2 apply. -/
def taxaFinal (p : Pedido) : Cents :=
  let bruto := taxaAposPrazo p.entrega p.validadeSuperior5 p.prazoCumprido
  if p.insuficienciaEconomica then bruto - taxaArt1 p.entrega.base p.validadeSuperior5
  else if p.ateUmAnoAposNascimento && p.entrega.normal then 0
  else if p.renovacaoEletronica && p.entrega.normal then reducaoEletronica bruto
  else bruto

/-- Source: Portaria 291/2017 [corpo] art. 7 n.º 4 (vigor 2023-06-02). An autonomous address change is exempt when done electronically or by an economically insufficient person (n.º 2). -/
def alteracaoMoradaIsenta (eletronica insuficiencia : Bool) : Bool := eletronica || insuficiencia

/-- Source: Portaria 291/2017 [corpo] art. 7 n.º 5 (vigor 2023-06-02). External service is exempt: economic insufficiency; prison director's request in recognised urgency with transport by the establishment; age 70+ with proven reduced mobility; receiving service without accessibility. -/
def servicoExternoIsento (insuficiencia pedidoPrisionalUrgente transporteEstabelecimento : Bool)
    (idade : Nat) (mobilidadeReduzida servicoSemAcessibilidade : Bool) : Bool :=
  insuficiencia || (pedidoPrisionalUrgente && transporteEstabelecimento) ||
    (decide (70 ≤ idade) && mobilidadeReduzida) || servicoSemAcessibilidade

theorem sobretaxa_validade_3eur (e : Entrega) : taxaArt1 e true = taxaArt1 e false + 300 := by
  cases e <;> decide

/-- The urgency/counter surcharge does not depend on validity: 15 € (urgent PT), 25 € (urgent abroad), 35 € (IRN counter). -/
theorem sobretaxa_urgente (v : Bool) :
    taxaArt1 .urgentePT v - taxaArt1 .normalPT v = 1500 ∧
    taxaArt1 .urgenteEstrangeiro v - taxaArt1 .normalEstrangeiro v = 2500 ∧
    taxaArt1 .balcaoIRN v - taxaArt1 .normalPT v = 3500 := by
  cases v <;> decide

/-- A missed deadline makes the urgent / counter request cost exactly the normal request. -/
theorem incumprimento_igual_normal (e : Entrega) (v : Bool) :
    taxaAposPrazo e v false = taxaArt1 e.base v := by
  cases e <;> rfl

/-- With economic insufficiency a normal-delivery card is free, and any other pays only the surcharge. -/
theorem insuficiente_paga_so_sobretaxa (p : Pedido) (h : p.insuficienciaEconomica = true) :
    taxaFinal p = (if p.entrega.normal || p.prazoCumprido then taxaArt1 p.entrega p.validadeSuperior5
      else taxaArt1 p.entrega.base p.validadeSuperior5) - taxaArt1 p.entrega.base p.validadeSuperior5 ∧
    (p.entrega.normal = true → taxaFinal p = 0) := by
  obtain ⟨e, v, c, r, i, n⟩ := p
  simp only at h; subst h
  refine ⟨rfl, ?_⟩
  intro hn
  cases e <;> cases v <;> simp_all [taxaFinal, taxaAposPrazo, Entrega.normal, Entrega.base, taxaArt1]

/-- Portaria 287/2017 art. 5 n.º 2 × Portaria 291/2017 art. 1: a holder under 25 always pays the "até 5 anos" fee. -/
theorem menor25_taxa_validade_curta (e : Entrega) (idade : Nat) (h : idade < 25) :
    taxaArt1 e (decide (validadeAnos idade > 5)) = taxaArt1 e false := by
  simp [validadeAnos, h]

/-- The 10 % electronic-renewal reduction never removes the 1 € owed to the AMA. -/
theorem renovacaoEletronica_mantem_ama (e : Entrega) (v : Bool) :
    amaDevido (taxaArt1 e v) (reducaoEletronica (taxaArt1 e v)) false false false = 100 := by
  cases e <;> cases v <;> decide

/-- Partial exemption (art. 7 n.º 3) of an urgent abroad request: if it counts as "isenção" no AMA amount is due; if it is only a "redução" (25 € of 45 € paid, 44 %) the 1 € is due. -/
theorem amaDevido_leituras_divergem :
    amaDevido 4500 2500 false true false = 0 ∧ amaDevido 4500 2500 false false false = 100 ∧
    amaDevido 3000 1500 false false false = 0 := by decide

/-! ## Portaria 207-A/2017 — aid for distillation alcohol -/

/-- Source: Portaria 207-A/2017 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Minimum alcoholic strength, in hundredths of % vol (92 % vol). -/
def tavMinimo : Nat := 9200

/-- Source: Portaria 207-A/2017 [decreto] art. 17 n.º 1 (vigor 2021-03-27). Tolerance when checking the strength: 0,2 % vol. -/
def toleranciaTav : Nat := 20

/-- Source: Portaria 207-A/2017 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Eligible raw alcohol: strength ≥ 92 % vol (checked with the art. 17 n.º 1 tolerance), from grape marc, wine lees or wine delivered for the art. 4 n.º 1 distillation, by producers established in the mainland. -/
def alcoolElegivel (tavMedido : Nat) (materiaPrimaConforme produtorContinente : Bool) : Bool :=
  decide (tavMinimo ≤ tavMedido + toleranciaTav) && materiaPrimaConforme && produtorContinente

theorem tolerancia_tav (t : Nat) :
    alcoolElegivel t true true = true ↔ 9180 ≤ t := by
  simp [alcoolElegivel, tavMinimo, toleranciaTav]

/-- Source: Portaria 207-A/2017 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Loss rate applied in the distillation: at least 1,5 % (milli-percent). -/
def quebraAplicada (quebraReal : Rate) : Rate := max quebraReal 1500

/-- Source: Portaria 207-A/2017 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Alcohol quantity credited from a theoretical quantity, after the applied loss (scaled by 100 000). -/
def quantidadeCreditada (teorica : Int) (quebraReal : Rate) : Int :=
  teorica * (100000 - quebraAplicada quebraReal)

/-- Source: Portaria 207-A/2017 [decreto] art. 14 n.º 2 (vigor 2021-03-27). Start of wine campaign N: 1 August of year N. -/
def inicioCampanha (n : Nat) : Date := ⟨n, 8, 1⟩

/-- Source: Portaria 207-A/2017 [decreto] art. 14 n.º 2 (vigor 2021-03-27). End of wine campaign N: 31 July of year N+1. -/
def fimCampanha (n : Nat) : Date := ⟨n + 1, 7, 31⟩

/-- Source: Portaria 207-A/2017 [decreto] art. 14 n.º 3 (vigor 2021-03-27). Aid applications for campaign N run from its start to 15 July of N+1. -/
def pedidoTempestivo (n : Nat) (d : Date) : Bool :=
  decide (inicioCampanha n ≤ d) && decide (d ≤ (⟨n + 1, 7, 15⟩ : Date))

/-- Source: Portaria 207-A/2017 [decreto] art. 14 n.ºs 6-7 (vigor 2021-03-27). An amendment is admissible: at most the second per application, by 15 July, no increase of the amount, before notice of any control and before preparation for hospital/pharmaceutical use. -/
def alteracaoAdmissivel (n : Nat) (d : Date) (alteracoesAnteriores : Nat) (montanteNovo montanteAnterior : Cents)
    (controloNotificado preparacaoIniciada : Bool) : Bool :=
  decide (alteracoesAnteriores < 2) && decide (d ≤ (⟨n + 1, 7, 15⟩ : Date)) &&
    decide (montanteNovo ≤ montanteAnterior) && !controloNotificado && !preparacaoIniciada

/-- Source: Portaria 207-A/2017 [decreto] art. 14 n.º 8 (vigor 2021-03-27). Denaturation is allowed only after five working days from the application/amendment and no later than the last day of the campaign. -/
def desnaturacaoPermitida (n : Nat) (diasUteisDesdeFormalizacao : Nat) (d : Date) : Bool :=
  decide (5 ≤ diasUteisDesdeFormalizacao) && decide (d ≤ fimCampanha n)

/-- Source: Portaria 207-A/2017 [decreto] art. 15 n.ºs 1, 3, 4 (vigor 2021-03-27). Payment deadline for hospital/pharmaceutical applications: three months from receipt, from the last amendment if any, or from the control report if sampled on site. -/
def prazoPagamentoHospitalar (rececao : Date) (ultimaAlteracao relatorioControlo : Option Date) : Date :=
  match relatorioControlo with
  | some r => addMonths r 3
  | none => match ultimaAlteracao with
    | some a => addMonths a 3
    | none => addMonths rececao 3

/-- Source: Portaria 207-A/2017 [decreto] art. 15 n.º 1 (vigor 2021-03-27). Hospital/pharmaceutical applications are paid by order of entry until the allocation runs out: amount paid given what earlier applications already used. -/
def pagamentoPorOrdem (dotacao jaPago pedido : Cents) : Cents :=
  max 0 (min pedido (dotacao - jaPago))

/-- Source: Portaria 207-A/2017 [decreto] art. 15 n.º 2 (vigor 2021-03-27). Other applications are paid by the end of the financial year; if the budget does not cover all, pro rata. -/
def pagamentoRateio (dotacao totalPedidos pedido : Cents) : Cents :=
  if totalPedidos ≤ dotacao then pedido else pedido * dotacao / totalPedidos

theorem rateio_le_pedido (dot tot ped : Int) (h0 : 0 ≤ ped) (hd : 0 ≤ dot) :
    pagamentoRateio dot tot ped ≤ ped := by
  simp only [Cents] at *
  unfold pagamentoRateio
  by_cases h : tot ≤ dot
  · rw [if_pos h]; exact Int.le_refl _
  · rw [if_neg h]
    have hpos : 0 < tot := by omega
    have hle : ped * dot ≤ ped * tot := Int.mul_le_mul_of_nonneg_left (by omega) h0
    calc ped * dot / tot ≤ ped * tot / tot := Int.ediv_le_ediv hpos hle
      _ = ped := Int.mul_ediv_cancel ped (by omega)

/-- Source: Portaria 207-A/2017 [decreto] art. 17 n.º 3 (vigor 2021-03-27). Controls: administrative on all applications; on-site on at least 5 % of the number and 5 % of the amount applied for. -/
def amostraControloSuficiente (controlosAdministrativos totalPedidos amostraPedidos : Nat)
    (amostraMontante totalMontante : Cents) : Bool :=
  decide (controlosAdministrativos = totalPedidos) && decide (100 * amostraPedidos ≥ 5 * totalPedidos) &&
    decide (100 * amostraMontante ≥ 5 * totalMontante)

/-! ## Portaria 328/2018 — Tech Visa -/

/-- Company data relevant to the art. 3 criteria. -/
structure EmpresaCandidata where
  legalmenteConstituida : Bool
  semDividasSSFisco : Bool
  semSalariosAtraso : Bool
  emReestruturacao : Bool
  identificaAreasCNQ : Bool
  anosConstituicao : Nat
  situacaoLiquida : Cents
  estabelecimentoEstavelAtividadeQualificada : Bool
  bensServicosInternacionalizaveis : Bool
  colaboradoresMinimosCompativeis : Bool
  responsavelResidentePT : Bool
  /-- Alínea k) ("[Anterior alínea h).]"): content not in the DB text. -/
  criterioAlineaK : Bool

/-- Source: Portaria 328/2018 [corpo] art. 3 (vigor 2022-01-29). Company certification criteria a)-k); f) positive net equity only for companies set up more than three years ago. -/
def empresaCumpreCriterios (c : EmpresaCandidata) : Bool :=
  c.legalmenteConstituida && c.semDividasSSFisco && c.semSalariosAtraso && !c.emReestruturacao &&
    c.identificaAreasCNQ && (decide (c.anosConstituicao ≤ 3) || decide (0 < c.situacaoLiquida)) &&
    c.estabelecimentoEstavelAtividadeQualificada && c.bensServicosInternacionalizaveis &&
    c.colaboradoresMinimosCompativeis && c.responsavelResidentePT && c.criterioAlineaK

/-- Source: Portaria 328/2018 [corpo] art. 4 n.º 2 (vigor 2022-01-29). Mainly active in the interior: more than half of the staff work in establishments in the Portaria 208/2017 territories. -/
def atividadeMaioritariaInterior (colaboradoresInterior colaboradoresTotal : Nat) : Bool :=
  decide (colaboradoresTotal < 2 * colaboradoresInterior)

/-- Source: Portaria 328/2018 [corpo] art. 4 n.º 1 b) (vigor 2022-01-29). Ceiling on workers hired simultaneously under the programme: 50 %, or 80 % for companies mainly active in the interior. -/
def limitePercentual (interior : Bool) : Nat := if interior then 80 else 50

/-- Source: Portaria 328/2018 [corpo] art. 4 n.ºs 1 b), 3 (vigor 2022-01-29). The programme workers stay within the ceiling, measured against the ERSS total. -/
def dentroLimite (trabalhadoresPrograma totalERSS colaboradoresInterior colaboradoresTotal : Nat) : Bool :=
  decide (100 * trabalhadoresPrograma ≤
    limitePercentual (atividadeMaioritariaInterior colaboradoresInterior colaboradoresTotal) * totalERSS)

/-- Source: Portaria 328/2018 [corpo] art. 4 n.º 1 d) (vigor 2022-01-29). Contract of at least 12 months with annual pay of at least 2,5 × IAS. -/
def contratoConforme (duracaoMeses : Nat) (vencimentoAnual ias : Cents) : Bool :=
  decide (12 ≤ duracaoMeses) && decide (25 * ias ≤ 10 * vencimentoAnual)

theorem limite_techvisa_interior (p t i c : Nat) (h : c < 2 * i) :
    dentroLimite p t i c = decide (100 * p ≤ 80 * t) := by
  simp [dentroLimite, atividadeMaioritariaInterior, limitePercentual, h]

/-- Source: Portaria 328/2018 [corpo] art. 5 n.º 1 (vigor 2022-01-29). Basic requirements: third-country national not permanently resident in the EU, regular tax/SS situation, no criminal record, aged 18 or more. -/
def trabalhadorRequisitosBase (estadoTerceiro residentePermanenteUE situacaoRegular semAntecedentes : Bool)
    (idade : Nat) : Bool :=
  estadoTerceiro && !residentePermanenteUE && situacaoRegular && semAntecedentes && decide (18 ≤ idade)

/-- Source: Portaria 328/2018 [corpo] art. 5 n.º 2 a) (vigor 2022-01-29). Highly qualified activity: ISCED-2011 level 6 or more, or level 5 with exceptional skills from at least 5 years' experience. -/
def atividadeAltamenteQualificada (nivelISCED anosExperiencia : Nat) (competenciasExcecionais : Bool) : Bool :=
  decide (6 ≤ nivelISCED) || (decide (nivelISCED = 5) && decide (5 ≤ anosExperiencia) && competenciasExcecionais)

/-- Source: Portaria 328/2018 [corpo] art. 5 n.º 2 (vigor 2022-01-29). Full worker eligibility for the term of responsibility (n.º 1 and n.º 2 a)-c)). -/
def trabalhadorElegivel (base : Bool) (nivelISCED anosExperiencia : Nat) (competenciasExcecionais : Bool)
    (duracaoMeses : Nat) (vencimentoAnual ias : Cents) (dominioLingua : Bool) : Bool :=
  base && atividadeAltamenteQualificada nivelISCED anosExperiencia competenciasExcecionais &&
    contratoConforme duracaoMeses vencimentoAnual ias && dominioLingua

theorem isced_abaixo5_inelegivel (n a : Nat) (c : Bool) (h : n < 5) :
    atividadeAltamenteQualificada n a c = false := by
  have h1 : decide (6 ≤ n) = false := by simp; omega
  have h2 : decide (n = 5) = false := by simp; omega
  simp [atividadeAltamenteQualificada, h1, h2]

inductive FuncaoTransferido | gestor | especialista | estagiario
  deriving DecidableEq, Repr

/-- Source: Portaria 328/2018 [corpo] art. 5-A a) (vigor 2022-01-29). Prior uninterrupted service in the group: at least `minimo` months, where the text gives only a range for the minimum (3 to 12 months for managers/specialists, 3 to 6 for trainees). -/
def periodoPrevioCumprido (f : FuncaoTransferido) (minimo meses : Nat) : Bool :=
  let teto := match f with | .estagiario => 6 | _ => 12
  decide (3 ≤ minimo) && decide (minimo ≤ teto) && decide (minimo ≤ meses)

/-- Source: Portaria 328/2018 [corpo] art. 5-A (vigor 2022-01-29). Intra-corporate transferee eligibility: a)-e). -/
def transferidoElegivel (f : FuncaoTransferido) (minimo meses : Nat)
    (contratoGrupo qualificacoesCompativeis seguroSaude garantiaCondicoes : Bool) : Bool :=
  periodoPrevioCumprido f minimo meses && contratoGrupo && qualificacoesCompativeis && seguroSaude &&
    garantiaCondicoes

/-- Finding 1: the minimum period is a range, so a specialist with 6 months qualifies on one reading and not on the other. -/
theorem transferidos_periodo_leituras_divergem :
    periodoPrevioCumprido .especialista 3 6 = true ∧ periodoPrevioCumprido .especialista 12 6 = false := by
  decide

/-- Source: Portaria 328/2018 [corpo] art. 7 n.º 5 (vigor 2022-01-29). Working days for adding elements after IAPMEI's notice of non-compliance. -/
def prazoElementosAdicionais : Nat := 3

/-- Source: Portaria 328/2018 [corpo] art. 7 n.º 6 (vigor 2022-01-29). Maximum working days from submission for the decision: 20, or 25 for a renewal; publication on the platform within 3 working days. -/
def prazoDecisao (renovacao : Bool) : Nat := if renovacao then 25 else 20

/-- Source: Portaria 328/2018 [corpo] art. 7 n.º 6 (vigor 2022-01-29). Working days to make the decision available on the platform. -/
def prazoDisponibilizacao : Nat := 3

/-- Source: Portaria 328/2018 [corpo] art. 7 n.º 6 (vigor 2022-01-29). Last day (day index) for the decision on an application submitted on day `submissao`. -/
def dataLimiteDecisao (submissao : Nat) (renovacao : Bool) : Nat :=
  addWorkdays submissao (prazoDecisao renovacao)

/-- Source: Portaria 328/2018 [corpo] art. 7 n.º 9 (vigor 2022-01-29). Issuing a term of responsibility without the art. 3 requirements or on false information excludes the company for 5 years. -/
def exclusaoAte (emissaoIrregular : Date) : Date := addYears emissaoIrregular 5

/-- Source: Portaria 328/2018 [corpo] art. 7 n.º 11 (vigor 2022-01-29). A term of responsibility is valid for 6 months from issue. -/
def termoValidoAte (emissao : Date) : Date := addMonths emissao 6

/-- Source: Portaria 328/2018 [corpo] art. 8 n.º 1 (vigor 2022-01-29). Certification is valid for five years, renewable for equal periods. -/
def certificacaoValidaAte (inicio : Date) (renovacoes : Nat) : Date := addYears inicio (5 * (renovacoes + 1))

/-- Source: Portaria 328/2018 [corpo] art. 8-A n.º 2 (vigor 2022-01-29); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The renewal request is timely if made at least one month
before the certification ends. -/
def renovacaoTempestiva (pedido fimCertificacao : Date) : Bool :=
  decide (pedido ≤ mesesAntes fimCertificacao 1)

/-- Request of 31 January for a term on 28 February: the last day was 28 January. -/
example : renovacaoTempestiva ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Portaria 328/2018 [corpo] art. 8-A n.º 1 (vigor 2022-01-29). On renewal the art. 4 n.º 1 b) ceiling is recomputed (on the ERSS before the renewal request, art. 4 n.º 3 c)). -/
def limiteRenovacao (trabalhadoresPrograma totalERSSRenovacao colaboradoresInterior colaboradoresTotal : Nat) : Bool :=
  dentroLimite trabalhadoresPrograma totalERSSRenovacao colaboradoresInterior colaboradoresTotal

/-- Finding 2: a renewal filed one month (≤ 31 days) before expiry can be decided, within the 25-working-day
deadline of art. 7 n.º 6, only after the certification has ended. -/
theorem renovacao_um_mes_insuficiente (pedido fim : Nat) (h : fim ≤ pedido + 31) :
    fim < dataLimiteDecisao pedido true := by
  have := addWorkdays25_ge pedido
  simp only [dataLimiteDecisao, prazoDecisao, if_pos]
  omega

/-- Concrete case: request on Monday 2026-03-02, certification ending 2026-04-02 (one month later). -/
example : renovacaoTempestiva ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ = true ∧
    Date.toDays ⟨2026, 4, 2⟩ < dataLimiteDecisao (Date.toDays ⟨2026, 3, 2⟩) true := by decide +kernel

end Law.Acts.Varios.P1900
