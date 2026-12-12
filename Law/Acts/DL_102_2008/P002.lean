import Law.Common
import Law.IVA.Rates
import Law.IVA.Regimes
import Law.Fiscal.CIVA_LGT
import Law.LGT.Deadlines
import Law.Prazos.Counting

/-!
# CIVA (DL 102/2008, annex IV): special-regime changes, EU small-business exemption, time limits, lists I and II

## Articles formalized
* 58-A: conditions of the exemption in other Member States (n.º 1), content of the prior notification
  (n.ºs 2–4), its update (n.ºs 5–6), start of the exemption (n.º 7), 35 working days to decide (n.º 8).
* 58-C: further communications (n.º 1), when the exemption ends (n.ºs 2–3), extra return (n.º 4).
* 59-C: option for the flat-rate farmers' scheme. 59-D: invoice wording, terms of the declaration, end.
* 61, 63, 64, 67: small retailers: entry, stock adjustment, opt-out and lock, 12-month bar, quarterly
  confirmation and payment, forced return to the normal regime.
* 94, 98: caducity, 25 € floor, deduction within four years, no annulment under the floor.
* Lists I and II: every verba in force is a constructor of `VerbaI` / `VerbaII`; the conditions and
  exclusions written in a verba are its arguments, and `cumpre` says whether they are met.

## Modelling choices and readings
* Working days: Monday to Friday, not a holiday of the calendar `C` (`Law.Prazos.Cal`), first day
  excluded. "15 dias" in tax procedure follows CC art. 279.º (LGT art. 57.º n.º 3): `ccEnd`.
* A declaration or payment whose term falls in August may be made until 31 August (LGT art. 57.º-A
  n.º 1): `agosto`. Fixed calendar dates (day 20, day 25) are given before any weekend transfer.
* Values outside the text (threshold of the other State, RMMG, limits of DL 97/2026) are parameters.
* Art. 63 n.ºs 3–4: whether the first day of effects counts in the five years is left open
  (`contaDia`); the answer matters only for opt-outs effective on 1 January.
* Art. 59-C n.º 4 with n.º 2: the five years may have to be over at the declaration or only at the date
  of its effects (`naDeclaracao`).
* Art. 64 n.º 2: "nos 12 meses seguintes ao da cessação" counts whole months after the month of
  cessation; a restart in the month of cessation itself is treated as barred too.
* Art. 94 n.º 2: the period counted from the notification is the one of LGT art. 45.º.
* Verba 2.6, "desde que prescrito por receita médica": governs only "calçado ortopédico" (singular).
  Verba 2.8, "desde que prescritas": read with "próteses capilares" only.
* Verba 2.23, as it now reads, does not apply to the operations listed in Lei 56/2023 art. 50.º; they
  are not in this verba here, and the former wording that may cover them (with its authentic
  interpretation by Lei 48/2026) is not modelled.
  Verbas 2.40 and 2.41 ended on 30 June 2025 (Lei 24-D/2022 art. 282.º n.º 4), although the
  consolidated text still prints them. So did verba 2.37 (Lei 12/2022 art. 330.º n.º 3): Lei 82/2023
  art. 244.º reworded it without touching that date, and is read here as not having revived it for
  later periods; on the opposite reading the date bound of `.v2_37` drops out.
  Verba 2.42.1 is tied to the dates of DL 97/2026 arts. 10.º, 18.º; its other conditions (art. 10.º) are one `Bool`.
* Verba 2.38: for periods other than 30 days the ceiling is taken in proportion to the days.
* Verba 2.27: materials outside the 20 % rule pay the normal rate (no other verba applies to them).

## Findings
* `importacao_cobrada_nao_anulada`: art. 94 n.º 5 lets the State collect less than 25 € on imports of
  small consignments, but art. 98 n.º 3 bars the annulment of any assessment under that limit, with
  no matching exception. Depends on reading "o limite previsto no n.º 5" as the 25 € alone.
* `conserva_molusco_nas_duas_listas`: a mollusc preserve with more than 50 % mollusc is in verba 1.3.2
  of list I (6 %) and in verba 1.2.1 of list II (13 %), and art. 18.º has no rule of precedence.
  Verba 1.3.2 got this wording from Lei 24-D/2022 and Lei 82/2023, verba 1.2.1 from Lei 42/2016.
  Taking verba 1.3.2 as the special (and later) rule removes the conflict.

## Observations (not claimed as errors)
* `cessacao58C_antecedencia`: leaving the exemption of another State takes effect 31 to 92 days later.
* `volta63_leituras`: an opt-out effective on 1 January costs five or six years by the reading chosen.
* `excesso_de_compras_um_trimestre`: a retailer above 50 000 € stays in the special regime during the
  first quarter of the next year (67 n.º 4), although no longer within art. 60.º n.º 1.
* `segundo_trimestre_sem_setembro`: the September extension for the second quarter (arts. 27.º n.º 10
  and 41.º n.º 10) has no counterpart for small retailers, who have until 31 August.
* `prazos_dos_dois_lados`: the State's ordinary period ends after the taxpayer's four years; with an
  error evident in the return it ends no later.
* `menos_mao_de_obra_mais_imposto`: verba 2.27 has a cliff at 20 % of materials.

## Left out
* 67 n.º 1 a) (reference to the declarations of start, change and cessation).
* 64 n.º 1 (discretionary measures against unjustified gains); 63 n.º 5 and 98 n.º 1 only as the
  effect date and the reference to LGT art. 78.º; 59-D n.º 1 (general reference to the duties of the
  exempt); effects of art. 58.º n.ºs 4 and 8 (in `Law.IVA.Regimes`); suspension causes of LGT
  art. 46.º enter as a list of intervals, and LGT art. 45.º n.ºs 3 and 5 are not applied.
* Regional versions of the rates and the regulations to which the verbas refer.
-/

namespace Law.Acts.DL_102_2008.P002
open Law Law.Date Law.Prazos
open Law.LGT.Deadlines (addYears caducityEnd extend)

/-! ## Common pieces -/

/-- `omega` after reading `Cents` as `Int`. -/
local macro "omegaC" : tactic => `(tactic| (simp only [Cents] at *; omega))

/-- A term ending in August may be met until 31 August (LGT 57.º-A n.º 1). -/
def agosto (t : Date) : Date := if t.m = 8 then ⟨t.y, 8, 31⟩ else t

/-- The same on day numbers. -/
def agostoDia (e : Nat) : Nat := if (ofDays e).m = 8 then toDays (agosto (ofDays e)) else e

/-- Last day of a declaration due within `k` working days of day `s`. -/
def prazoUteis (C : Cal) (s : Date) (k : Nat) : Nat := agostoDia (addC C.biz s.toDays k)

/-- First day of the tax period after the one containing `d` (`p` = 1 monthly, 3 quarterly). -/
def periodoSeguinte (p : Nat) (d : Date) : Date :=
  let n := ((12 * d.y + (d.m - 1)) / p + 1) * p
  ⟨n / 12, n % 12 + 1, 1⟩

/-- Effects of a declaration that "só pode ser apresentada durante o mês de janeiro do ano seguinte"
to the year in which the conditions were met, "produzindo efeitos a partir de 1 de janeiro". -/
def opcaoEmJaneiro (anoCondicoes : Nat) (decl : Date) : Option Date :=
  if decl.m = 1 ∧ decl.y = anoCondicoes + 1 then some ⟨decl.y, 1, 1⟩ else none

/-! ## Art. 58.º-A: exemption in other Member States -/

/-- A national taxable person asking for the exemption in one other Member State. -/
structure Pedido58A where
  /-- seat or domicile in national territory -/
  sedeEmPortugal : Bool
  /-- annual turnover in that Member State -/
  volumeNoEstado : Cents
  /-- threshold fixed by that Member State -/
  limiarDoEstado : Cents
  /-- annual turnover in the European Union -/
  volumeUE : Cents
  /-- the AT was notified beforehand, for that State -/
  notificouAntes : Bool
  /-- the AT gave an individual number with the suffix 'EX' -/
  numeroEX : Bool

/-- Source: DL 102/2008 [anexo4] art. 58-A n.º 1 b) (vigor 2025-03-29). Union turnover ceiling, 100 000 €. -/
def limiarUE : Cents := 10000000

/-- Source: DL 102/2008 [anexo4] art. 58-A n.º 1 (vigor 2025-03-29). All conditions, cumulative. -/
def isento58A (p : Pedido58A) : Bool :=
  p.sedeEmPortugal && decide (p.volumeNoEstado ≤ p.limiarDoEstado) && decide (p.volumeUE ≤ limiarUE) &&
    p.notificouAntes && p.numeroEX

/-- Year to which a reported turnover refers. -/
inductive Periodo
  | anoCorrente      -- before the notification, current civil year
  | anoAnterior
  | doisAnosAntes
  deriving DecidableEq, Repr

/-- How a State's scheme shapes the report: number of separate thresholds by sector (1 if there is a
single one), and whether exceeding the threshold in the two previous years excludes the exemption. -/
structure RegimeEstado where
  limiares : Nat
  contaDoisAnos : Bool

/-- Source: DL 102/2008 [anexo4] art. 58-A n.ºs 2 c), 2 d), 4 (vigor 2025-03-29). Years to be reported for a State. -/
def periodosADeclarar (r : RegimeEstado) : List Periodo :=
  [.anoAnterior, .anoCorrente] ++ if r.contaDoisAnos then [.doisAnosAntes] else []

/-- A prior notification. States are numbered and 0 is Portugal; `valor e k p` is the turnover given
for State `e`, threshold `k`, period `p`. -/
structure Notificacao where
  viaEletronica : Bool
  nome : Bool
  atividade : Bool
  formaJuridica : Bool
  endereco : Bool
  /-- States where the exemption is wanted -/
  pretendidos : List Nat
  valor : Nat → Nat → Periodo → Option Cents

/-- Source: DL 102/2008 [anexo4] art. 58-A n.ºs 2, 3, 4 (vigor 2025-03-29). The notification is complete.

Turnover is reported for Portugal and for each of the other States (`demais`), not only for those where
the exemption is wanted; with several thresholds, separately for each. -/
def notificacaoCompleta (demais : List Nat) (regime : Nat → RegimeEstado) (n : Notificacao) : Bool :=
  n.viaEletronica && n.nome && n.atividade && n.formaJuridica && n.endereco && !n.pretendidos.isEmpty &&
    (0 :: demais).all fun e => (List.range (regime e).limiares).all fun k =>
      (periodosADeclarar (regime e)).all fun p => (n.valor e k p).isSome

/-- Source: DL 102/2008 [anexo4] art. 58-A n.ºs 5, 6 (vigor 2025-03-29). An update of the notification is in order:
made before the change, with the EX number, and each item of n.º 2 is either in it or was already given.

`jaComunicado i` means that item `i`, as it will stand after the change, was communicated earlier. -/
def atualizacaoRegular {Item : Type} (itens : List Item) (antesDaAlteracao indicaNumeroEX : Bool)
    (jaComunicado naAtualizacao : Item → Bool) : Bool :=
  antesDaAlteracao && indicaNumeroEX && itens.all fun i => jaComunicado i || naAtualizacao i

/-- What opens the exemption: the first notification (n.º 2) or an update (n.º 5). -/
inductive Via58A
  | primeira (numeroInformado : Option Date)
  | atualizacao (numeroConfirmado : Option Date)

/-- Source: DL 102/2008 [anexo4] art. 58-A n.º 7 (vigor 2025-03-29). First day of the exemption in the other State:
when the AT informs the number, or when it confirms it. `none`: not yet. -/
def inicio58A : Via58A → Option Date
  | .primeira d => d
  | .atualizacao d => d

/-- Source: DL 102/2008 [anexo4] art. 58-A n.º 8 (vigor 2025-03-29). Last day for the AT to grant, confirm or refuse
the number: 35 working days after reception; no fixed term in specific situations of fraud prevention. -/
def prazoDecisao58A (C : Cal) (rececao : Date) (prevencaoEvasao : Bool) : Option Nat :=
  if prevencaoEvasao then none else some (addC C.biz rececao.toDays 35)

/-- The 35 working days are never less than 47 calendar days, whatever the holidays. -/
theorem decisao58A_minimo (C : Cal) (r : Date) :
    ∃ e, prazoDecisao58A C r false = some e ∧ r.toDays + 47 ≤ e := by
  refine ⟨_, rfl, ?_⟩
  have h1 := (bizW_bounds r.toDays 35 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) r.toDays 35
  omega

/-! ## Art. 58.º-C: further obligations of those exempt abroad -/

/-- Events to be communicated under n.º 1 a) to d). -/
inductive Evento58C
  /-- decision to stop using the exemption in one or more States; date of reception by the AT -/
  | desistencia (rececao : Date)
  /-- end of taxable operations in one or more of those States -/
  | fimDasOperacoes (d : Date)
  /-- change of the Member State of establishment -/
  | mudancaDeEstabelecimento (d : Date)
  /-- the 100 000 € Union ceiling was exceeded -/
  | limiarUEExcedido (d : Date)

/-- Source: DL 102/2008 [anexo4] art. 58-C n.º 1 (vigor 2025-03-29). Last day to communicate, counted from the event;
a) has no term. -/
def prazo58C (C : Cal) : Evento58C → Option Nat
  | .desistencia _ => none
  | .fimDasOperacoes d => some (prazoUteis C d 5)
  | .mudancaDeEstabelecimento d => some (prazoUteis C d 5)
  | .limiarUEExcedido d => some (prazoUteis C d 15)

/-- Source: DL 102/2008 [anexo4] art. 58-C n.º 2 (vigor 2025-03-29). End of the exemption after a voluntary exit: first day of
the next civil quarter, or of its second month when received in the last month of a quarter. -/
def cessacao58C (r : Date) : Date :=
  let i := 12 * r.y + (r.m - 1)
  let q := (i / 3 + 1) * 3
  let n := if i % 3 = 2 then q + 1 else q
  ⟨n / 12, n % 12 + 1, 1⟩

/-- Source: DL 102/2008 [anexo4] art. 58-C n.ºs 2, 3 (vigor 2025-03-29). Day from which the exemption no longer applies.

The article gives no date for the change of establishment (c); the seat in Portugal required by the
conditions of the scheme is then missing. -/
def efeito58C : Evento58C → Option Date
  | .desistencia r => some (cessacao58C r)
  | .fimDasOperacoes d => some d
  | .mudancaDeEstabelecimento _ => none
  | .limiarUEExcedido d => some d

/-- First day of the civil quarter of `d`. -/
def inicioTrimestre (d : Date) : Date := ⟨d.y, (d.m - 1) / 3 * 3 + 1, 1⟩

/-- Source: DL 102/2008 [anexo4] art. 58-C n.º 4 (vigor 2025-03-29). Value to declare when the Union ceiling is exceeded on
`d`: operations from the start of the quarter to that day. Due in the 15 working days of n.º 1 d). -/
def valorDeclaracaoExcesso (ops : List (Date × Cents)) (d : Date) : Cents :=
  ((ops.filter fun o => decide ((inicioTrimestre d).key ≤ o.1.key) && decide (o.1.key ≤ d.key)).map
    Prod.snd).sum

/-- `cessacao58C` month by month: offset in years and month of the first day taxed. -/
def mesCessacao : Nat → Nat × Nat
  | 1 | 2 => (0, 4) | 3 => (0, 5) | 4 | 5 => (0, 7) | 6 => (0, 8) | 7 | 8 => (0, 10) | 9 => (0, 11)
  | 10 | 11 => (1, 1) | _ => (1, 2)

theorem cessacao58C_mes (y m d : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    cessacao58C ⟨y, m, d⟩ = ⟨y + (mesCessacao m).1, (mesCessacao m).2, 1⟩ := by
  have hm : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
      m = 11 ∨ m = 12 := by omega
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals
    simp only [cessacao58C, mesCessacao, Date.mk.injEq]
    split <;> refine ⟨?_, ?_, trivial⟩ <;> omega

/-- A voluntary exit takes effect between 31 and 92 days after the AT receives it. -/
theorem cessacao58C_antecedencia (y m d : Nat) (hy : 1 ≤ y) (hv : (⟨y, m, d⟩ : Date).valid = true) :
    toDays ⟨y, m, d⟩ + 31 ≤ toDays (cessacao58C ⟨y, m, d⟩) ∧
    toDays (cessacao58C ⟨y, m, d⟩) ≤ toDays ⟨y, m, d⟩ + 92 := by
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  rw [cessacao58C_mes y m d h1 h2]
  have hm : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
      m = 11 ∨ m = 12 := by omega
  have hl := Law.LGT.Deadlines.isLeap_iff y
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals
    simp only [mesCessacao, toDays, daysInMonth] at h4 ⊢
    simp at h4 ⊢
  case inr.inl =>
    split at h4
    · rename_i hb
      have := hl.1 hb
      omega
    · rename_i hb
      have : ¬ ((y % 4 = 0 ∧ y % 100 ≠ 0) ∨ y % 400 = 0) := fun h => hb (hl.2 h)
      omega
  all_goals omega

/-! ## Art. 59.º-C: option for the flat-rate farmers' scheme -/

/-- Scheme in which the farmer is when choosing. -/
inductive Enquadramento | normal | isento
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. 59-C n.ºs 1, 2, 3 (vigor 1900-01-01). Effects of the option declared on `decl` by a
farmer who met the conditions in year `anoCondicoes`; `none` if the declaration is not admissible.

`regularizou`: from the normal regime, the deductions on fixed assets and year-end stock are adjusted
as art. 54.º n.º 4 requires; that adjustment does not arise for someone already exempt. -/
def opcao59C (e : Enquadramento) (reuneCondicoes regularizou : Bool) (anoCondicoes : Nat) (decl : Date) :
    Option Date :=
  if !reuneCondicoes then none else
  match e with
  | .normal => if regularizou then opcaoEmJaneiro anoCondicoes decl else none
  | .isento => some decl

/-- Source: DL 102/2008 [anexo4] art. 59-C n.º 4 (vigor 1900-01-01). Whoever gave up the scheme on `renuncia` must stay five
years in the regime chosen; a new option declared on `decl` with effects on `efeito` respects that.

`naDeclaracao = true`: the five years must be over when the declaration is filed; `false`: they must be
over on the date from which it takes effect. -/
def permanencia59C (naDeclaracao : Bool) (renuncia decl efeito : Date) : Bool :=
  decide ((addYears renuncia 5).key ≤ (if naDeclaracao then decl else efeito).key)

/-- From the normal regime the two readings part exactly when the five years end in January, after
the 1st and not after the declaration: there the new option takes effect before they are over. -/
theorem permanencia59C_leituras (r decl ef : Date) (a : Nat) (h : opcaoEmJaneiro a decl = some ef)
    (hd : 1 ≤ decl.d) :
    permanencia59C true r decl ef ≠ permanencia59C false r decl ef ↔
      ef.key < (addYears r 5).key ∧ (addYears r 5).key ≤ decl.key := by
  unfold opcaoEmJaneiro at h
  split at h
  · rename_i hj
    cases h
    obtain ⟨y, m, d⟩ := decl
    simp only at hj hd
    obtain ⟨rfl, _⟩ := hj
    simp only [permanencia59C, key, ite_true, Bool.false_eq_true, ite_false, ne_eq, decide_eq_decide]
    omega
  · cases h

/-! ## Art. 59.º-D: invoices, declaration of changes and end of the scheme -/

/-- Source: DL 102/2008 [anexo4] art. 59-D n.º 2 (vigor 2025-03-29). Wording required on invoices for the sales and services
that give the flat-rate compensation. -/
def mencao59D : String := "IVA - regime forfetário"

/-- Source: DL 102/2008 [anexo4] art. 59-D n.º 2 (vigor 2025-03-29). The invoice carries the wording when it must. -/
def faturaConforme59D (operacaoComCompensacao : Bool) (mencoes : List String) : Bool :=
  !operacaoComCompensacao || mencoes.contains mencao59D

/-- Why the conditions of the scheme are no longer met, or the AT's notification to declare it. -/
inductive Fim59D
  /-- turnover of civil year `ano` above the exemption threshold -/
  | volumeDoAno (ano : Nat)
  /-- threshold exceeded by more than 25 % during the year, on `d` -/
  | toleranciaExcedida (d : Date)
  /-- another condition of the exemption no longer met since `d` -/
  | outraCondicao (d : Date)
  /-- AT notification after an indirect assessment above the threshold -/
  | notificacaoMetodosIndiretos (notificacao : Date)
  /-- farming activities stopped on `d` -/
  | fimDaAtividade (d : Date)
  /-- AT notification on sound evidence that farming stopped on `fim` -/
  | notificacaoPorIndicios (notificacao fim : Date)

/-- Day from which the 15 working days run. -/
def inicioPrazo59D : Fim59D → Date
  | .volumeDoAno a => ⟨a, 12, 31⟩
  | .toleranciaExcedida d | .outraCondicao d | .fimDaAtividade d => d
  | .notificacaoMetodosIndiretos n | .notificacaoPorIndicios n _ => n

/-- Source: DL 102/2008 [anexo4] art. 59-D n.ºs 3, 4 (vigor 2025-03-29). Last day to file the declaration of changes: 15
working days in every case, by its own rule or through the terms of the exemption scheme. -/
def prazo59D (C : Cal) (f : Fim59D) : Nat := prazoUteis C (inicioPrazo59D f) 15

/-- Source: DL 102/2008 [anexo4] art. 59-D n.º 6 (vigor 2025-03-29). When farming stops, the scheme ends at that moment,
whether the farmer declares it or the AT finds out. `none`: the article fixes no date; the rules on
the exemption apply. -/
def cessacao59D : Fim59D → Option Date
  | .fimDaAtividade d => some d
  | .notificacaoPorIndicios _ fim => some fim
  | _ => none

/-! ## Arts. 61.º, 63.º, 64.º: entering and leaving the small retailers' scheme -/

/-- Source: DL 102/2008 [anexo4] art. 61 n.ºs 1, 2 (vigor 1900-01-01). Entry from the normal regime: conditions met in year
`ano`, declaration in January of the next one, effects from 1 January. -/
def entrada61 (reuneCondicoes : Bool) (ano : Nat) (decl : Date) : Option Date :=
  if reuneCondicoes then opcaoEmJaneiro ano decl else none

/-- Source: DL 102/2008 [anexo4] art. 61 n.º 3 (vigor 1900-01-01). Input VAT a retailer in the scheme may deduct: only on the
goods of n.º 2 of the previous article (investment goods and others for the business's own use). -/
def dedutivel61 (bensDoN2 : Bool) (iva : Cents) : Cents := if bensDoN2 then iva else 0

/-- Source: DL 102/2008 [anexo4] art. 61 n.º 4 (vigor 1900-01-01). Sum to add to the first return in the scheme for the stock
left at year end: the VAT deducted on it plus 25 % of that VAT. In 10⁻⁵ cent. -/
def acertoExistencias61 (ivaDeduzido : Cents) : Int := ivaDeduzido * 25000 + ivaDeduzido * 100000

/-- The stock adjustment is neutral: VAT deducted and then adjusted costs the same as buying that
stock inside the scheme (VAT borne without deduction, plus the 25 % tax on it). -/
theorem acerto61_neutro (iva : Cents) :
    acertoExistencias61 iva = (iva - dedutivel61 false iva) * 100000 +
      Law.IVA.Regimes.imposto60 iva 0 0 := by
  simp [acertoExistencias61, dedutivel61, Law.IVA.Regimes.imposto60]; omegaC

/-- How the opt-out is declared. -/
inductive Declaracao63 | inicio | alteracoes
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. 63 n.ºs 1, 2 (vigor 1900-01-01). Start of the normal regime for a retailer who could use
the scheme and opts out: at once with the declaration of start; with a declaration of changes, the tax
period after the one in which it is filed (`p` months per period). -/
def renuncia63 (suscetivel : Bool) (k : Declaracao63) (p : Nat) (decl : Date) : Option Date :=
  if !suscetivel then none else
  match k with
  | .inicio => some decl
  | .alteracoes => some (periodoSeguinte p decl)

/-- Year in which the five years from `e` are completed. If the first day counts (`contaDia`), they
end on the eve of the anniversary, which for 1 January falls in the year before. -/
def anoTermo63 (contaDia : Bool) (e : Date) : Nat :=
  if contaDia = true ∧ e.m = 1 ∧ e.d = 1 then e.y + 4 else e.y + 5

/-- Source: DL 102/2008 [anexo4] art. 63 n.ºs 3, 4 (vigor 1900-01-01). Return to the scheme after an opt-out effective on `e`:
declaration only in January of a year after the one in which the five years end, effects from 1 January.

The retailer must of course still meet the conditions of the scheme, which are not repeated here. -/
def volta63 (contaDia : Bool) (e decl : Date) : Option Date :=
  if decl.m = 1 ∧ anoTermo63 contaDia e < decl.y then some ⟨decl.y, 1, 1⟩ else none

/-- Source: DL 102/2008 [anexo4] art. 63 n.º 5 (vigor 1900-01-01). Early return on request when the conditions of the activity
changed essentially: effects from the date stated in the notification that grants it. -/
def voltaAntecipada63 (modificacaoEssencial requereu : Bool) (dataNoDeferimento : Option Date) :
    Option Date :=
  if modificacaoEssencial && requereu then dataNoDeferimento else none

/-- Under either reading, whoever returns by n.º 4 spent at least five years in the normal regime. -/
theorem volta63_cinco_anos (c : Bool) (e decl r : Date) (hm : e.m ≤ 12) (hd : e.d ≤ 31)
    (h : volta63 c e decl = some r) : (addYears e 5).key ≤ r.key := by
  unfold volta63 at h
  split at h
  · rename_i hj
    cases h
    have hy := hj.2
    simp only [addYears, key]
    have := Nat.min_le_left e.d (daysInMonth (e.y + 5) e.m)
    unfold anoTermo63 at hy
    split at hy
    · rename_i h1
      rw [h1.2.1, h1.2.2] at *
      omega
    · omega
  · cases h

/-- The two readings differ only for opt-outs effective on 1 January, and only on a return declared
in January five years later: one allows it, the other requires a sixth year. -/
theorem volta63_leituras (e decl : Date) :
    volta63 true e decl ≠ volta63 false e decl ↔ e.m = 1 ∧ e.d = 1 ∧ decl.m = 1 ∧ decl.y = e.y + 5 := by
  obtain ⟨ey, em, ed⟩ := e
  obtain ⟨y, m, d⟩ := decl
  simp only [volta63, anoTermo63, true_and, Bool.false_eq_true, false_and, ite_false]
  by_cases h1 : em = 1 ∧ ed = 1 <;> by_cases hm : m = 1 <;> simp [h1, hm]
  · by_cases h2 : ey + 5 < y
    · rw [if_pos (by omega), if_pos h2]; simp; omega
    · by_cases h3 : ey + 4 < y
      · rw [if_pos h3, if_neg h2]; simp; omega
      · rw [if_neg h3, if_neg h2]; simp; omega
  · intro a b; exact absurd ⟨a, b⟩ h1

/-- That is the case of every opt-out declared by a quarterly filer in the last quarter. -/
theorem renuncia63_ultimo_trimestre (y m d : Nat) (h1 : 10 ≤ m) (h2 : m ≤ 12) :
    renuncia63 true .alteracoes 3 ⟨y, m, d⟩ = some ⟨y + 1, 1, 1⟩ := by
  simp only [renuncia63, periodoSeguinte, Bool.not_true, Bool.false_eq_true, ite_false, Option.some.injEq,
    Date.mk.injEq]
  refine ⟨?_, ?_, trivial⟩ <;> omega

/-- Source: DL 102/2008 [anexo4] art. 64 n.º 2 (vigor 1900-01-01). A trader who was in the normal regime on ceasing activity
and restarts it or another one in the 12 months after the month of cessation cannot use the scheme. -/
def impedido64 (normalNaCessacao : Bool) (cessacao reinicio : Date) : Bool :=
  normalNaCessacao && decide (cessacao.key ≤ reinicio.key) &&
    decide (12 * reinicio.y + reinicio.m ≤ 12 * cessacao.y + cessacao.m + 12)

/-! ## Art. 67.º: returns and payment of small retailers -/

/-- Source: DL 102/2008 [anexo4] art. 67 n.º 1 b) (vigor 2025-07-01). Term to confirm the provisional return of quarter `q` of
year `y`: day 20 of the second month after the quarter. -/
def confirmacao67 (y q : Nat) : Date :=
  ⟨(Law.Fiscal.CIVA_LGT.plus2 y (3 * q)).1, (Law.Fiscal.CIVA_LGT.plus2 y (3 * q)).2, 20⟩

/-- Source: DL 102/2008 [anexo4] art. 67 n.º 1 b) (vigor 2025-07-01). Term of payment: day 25 of the same month. -/
def pagamento67 (y q : Nat) : Date :=
  ⟨(Law.Fiscal.CIVA_LGT.plus2 y (3 * q)).1, (Law.Fiscal.CIVA_LGT.plus2 y (3 * q)).2, 25⟩

/-- For the second quarter, the normal regime has until 20 and 25 September; a small retailer, with
the general August rule, only until 31 August. In the other quarters the terms coincide. -/
theorem segundo_trimestre_sem_setembro (y : Nat) :
    agosto (confirmacao67 y 2) = ⟨y, 8, 31⟩ ∧ agosto (pagamento67 y 2) = ⟨y, 8, 31⟩ ∧
    Law.Fiscal.CIVA_LGT.declTrim y 2 = ⟨y, 9, 20⟩ ∧ Law.Fiscal.CIVA_LGT.pagTrim y 2 = ⟨y, 9, 25⟩ ∧
    ∀ q, q ≠ 2 → confirmacao67 y q = Law.Fiscal.CIVA_LGT.declTrim y q ∧
      pagamento67 y q = Law.Fiscal.CIVA_LGT.pagTrim y q := by
  refine ⟨rfl, rfl, rfl, rfl, ?_⟩
  intro q hq
  simp [confirmacao67, pagamento67, Law.Fiscal.CIVA_LGT.declTrim, Law.Fiscal.CIVA_LGT.pagTrim, hq]

/-- What forces a retailer out of the scheme. -/
inductive Saida67
  /-- purchases of civil year `ano` no longer fit the scheme (n.º 2) -/
  | volumeDeCompras (ano : Nat)
  /-- IRS income finally fixed on `d` from purchases above the limits (n.º 3) -/
  | fixacaoIRS (d : Date)
  /-- since `d`: excluded operations, or organised accounts kept or required (n.º 5) -/
  | operacoesOuContabilidade (d : Date)

/-- Source: DL 102/2008 [anexo4] art. 67 n.º 2 (vigor 2025-07-01). The purchases of the year force the normal regime: more than
50 000 €, or less than 90 % of them for resale without transformation. -/
def obrigaNormal67 (comprasRevenda comprasTotal : Cents) : Bool :=
  !(Law.IVA.Regimes.retalhista comprasRevenda comprasTotal &&
    decide (comprasTotal ≤ Law.IVA.Regimes.limiar60))

/-- Source: DL 102/2008 [anexo4] art. 67 n.ºs 2, 3, 5 (vigor 2025-07-01). First and last day to file the declaration of changes:
January of the next year, or within 15 days of the event. -/
def prazo67 (C : Cal) : Saida67 → Nat × Nat
  | .volumeDeCompras a => (toDays ⟨a + 1, 1, 1⟩, toDays ⟨a + 1, 1, 31⟩)
  | .fixacaoIRS d | .operacoesOuContabilidade d => (d.toDays, agostoDia (ccEnd C d.toDays 15))

/-- Source: DL 102/2008 [anexo4] art. 67 n.ºs 4, 5 (vigor 2025-07-01). Start of the normal regime: the quarter after the one in
which the declaration became compulsory, or at once in the cases of n.º 5.

The declaration is taken to be compulsory from the fixing of the IRS income, not from the end of the
15 days. -/
def inicioNormal67 : Saida67 → Date
  | .volumeDeCompras a => periodoSeguinte 3 ⟨a + 1, 1, 1⟩
  | .fixacaoIRS d => periodoSeguinte 3 d
  | .operacoesOuContabilidade d => d

/-- A retailer whose purchases pass 50 000 € in one year fails the test of the scheme for the next
one, but the normal regime starts only on 1 April. -/
theorem excesso_de_compras_um_trimestre (a : Nat) (revenda compras servicos : Cents)
    (h : compras > Law.IVA.Regimes.limiar60) :
    obrigaNormal67 revenda compras = true ∧
    Law.IVA.Regimes.elegivel60 revenda compras servicos = false ∧
    inicioNormal67 (.volumeDeCompras a) = ⟨a + 1, 4, 1⟩ := by
  have hn : ¬ compras ≤ Law.IVA.Regimes.limiar60 := by omegaC
  refine ⟨by simp [obrigaNormal67, hn], by simp [Law.IVA.Regimes.elegivel60, hn], ?_⟩
  simp only [inicioNormal67, periodoSeguinte, Date.mk.injEq]
  refine ⟨?_, ?_, trivial⟩ <;> omegaC

/-! ## Arts. 94.º and 98.º: time limits and the 25 € floor -/

/-- Tax to be assessed. `notificacaoAdquirente`: for an additional assessment under art. 78.º-C, the
day the buyer was notified of the seller's request. -/
structure Liquidacao where
  exigibilidade : Date
  erroNaDeclaracao : Bool
  territorioOuContaNaoDeclarada : Bool
  notificacaoAdquirente : Option Date

def Liquidacao.facto (l : Liquidacao) : Law.LGT.Deadlines.Fact :=
  ⟨.ivaOrWithholding, l.exigibilidade, l.territorioOuContaNaoDeclarada, l.erroNaDeclaracao⟩

/-- Source: DL 102/2008 [anexo4] art. 94 n.ºs 1, 2 (vigor 2021-01-01). Last day to notify the assessment: the general tax law's
period (from 1 January after the tax became chargeable), or the same period from the notification of
the buyer. `susp` lists the suspensions as (first day, length). -/
def fimCaducidade94 (l : Liquidacao) (susp : List (Nat × Nat)) : Nat :=
  match l.notificacaoAdquirente with
  | none => extend (toDays (caducityEnd l.facto)) susp
  | some n => extend (toDays (addYears n (Law.LGT.Deadlines.caducityYears l.facto))) susp

/-- Source: DL 102/2008 [anexo4] art. 94 n.ºs 3, 4 (vigor 2021-01-01). A correction or official assessment may be completed or
changed on `dia`: within the period, on elements learnt later, and with a notification that states the
new elements and how the tax administration came to know them (otherwise it is void). -/
def alteracaoValida94 (l : Liquidacao) (susp : List (Nat × Nat)) (dia : Nat)
    (novosElementosSupervenientes indicaElementos indicaActosOuFactos : Bool) : Bool :=
  decide (dia ≤ fimCaducidade94 l susp) && novosElementosSupervenientes && indicaElementos &&
    indicaActosOuFactos

/-- Source: DL 102/2008 [anexo4] art. 94 n.º 5 (vigor 2021-01-01). Floor for collection: 25 €. -/
def minimoCobranca : Cents := 2500

/-- Source: DL 102/2008 [anexo4] art. 94 n.º 5 (vigor 2021-01-01). The AT collects the assessed sum, or extracts the
certificate of debt: not below 25 €, except on imports of small consignments of up to 150 €.

`importacao`: intrinsic value of the consignment, if the assessment comes from such an import. -/
def cobra94 (importacao : Option Cents) (valor : Cents) : Bool :=
  decide (minimoCobranca ≤ valor) ||
    match importacao with
    | some v => decide (v ≤ 15000)
    | none => false

/-- Source: DL 102/2008 [anexo4] art. 94 n.º 6 (vigor 2021-01-01). Official assessments of one civil year notified together: the
floor applies to the yearly sum. -/
def cobraAnual94 (periodos : List Cents) : Bool := cobra94 none periodos.sum

/-- Notified together, debts that would each be dropped are collected: four quarters of 24 €. -/
theorem cobraAnual_soma_pequenas :
    cobra94 none 2400 = false ∧ cobraAnual94 [2400, 2400, 2400, 2400] = true := by decide

/-- Source: DL 102/2008 [anexo4] art. 98 n.º 1 (vigor 2025-07-01). Official revision is due when the services are to blame for an
assessment above the tax owed (under the general tax law's rules on revision). -/
def revisaoOficiosa98 (imputavelAosServicos : Bool) (liquidado devido : Cents) : Bool :=
  imputavelAosServicos && decide (liquidado > devido)

/-- Source: DL 102/2008 [anexo4] art. 98 n.º 2 (vigor 2025-07-01). Last day to exercise the right to deduct, or to recover tax
paid in excess: four years after the right arose or after the payment, unless a special rule applies. -/
def fimDeducao98 (prazoEspecial : Option Date) (nascimentoOuPagamento : Date) : Date :=
  prazoEspecial.getD (addYears nascimentoOuPagamento 4)

/-- Source: DL 102/2008 [anexo4] art. 98 n.º 3 (vigor 2025-07-01). An assessment may be annulled only if its value is not under
the floor for collection. Literal reading: the 25 € alone. -/
def anulavel98 (valor : Cents) : Bool := decide (minimoCobranca ≤ valor)

/-- Other reading: the floor comes with its exception for small imports. -/
def anulavel98ComExcecao (importacao : Option Cents) (valor : Cents) : Bool := cobra94 importacao valor

/-- FINDING: on an import of up to 150 €, VAT under 25 € is collected, but under the literal reading
its assessment cannot be annulled, even when wrong. The other reading restores the symmetry. -/
theorem importacao_cobrada_nao_anulada (v valor : Cents) (hv : v ≤ 15000) (h : valor < 2500) :
    cobra94 (some v) valor = true ∧ anulavel98 valor = false ∧
      anulavel98ComExcecao (some v) valor = true := by
  have : ¬ minimoCobranca ≤ valor := by unfold minimoCobranca; omegaC
  simp [cobra94, anulavel98, anulavel98ComExcecao, hv, this]

/-- Same tax, both sides, from the day `d` it became chargeable and deductible. In the ordinary case
the State's period ends after the taxpayer's; with an error evident in the return, not after. -/
theorem prazos_dos_dois_lados (d : Date) (h1 : 1 ≤ d.m) (hm : d.m ≤ 12) (h2 : 1 ≤ d.d) (hd : d.d ≤ 31) :
    (fimDeducao98 none d).key < (caducityEnd (Liquidacao.facto ⟨d, false, false, none⟩)).key ∧
    (caducityEnd (Liquidacao.facto ⟨d, true, false, none⟩)).key ≤ (fimDeducao98 none d).key := by
  have a := Law.LGT.Deadlines.dim_bounds (d.y + 4) d.m
  have b := Law.LGT.Deadlines.dim_bounds (d.y + 1 + 4) 1
  have c := Law.LGT.Deadlines.dim_bounds (d.y + 1 + 3) 1
  simp [fimDeducao98, caducityEnd, Liquidacao.facto, Law.LGT.Deadlines.diesAQuo,
    Law.LGT.Deadlines.caducityYears, addYears, key]
  omega

/-! ## Lists I and II (reduced and intermediate rate) -/

open Law.IVA (Category RateTable rateOf mainland)

/-- Water, as verbas 1.7 (list I) and 1.11 (list II) describe it. -/
structure Agua where
  /-- "de nascente, minerais, medicinais e de mesa" -/
  nascenteMineralMedicinalMesa : Bool
  /-- "gaseificadas ou adicionadas de gás carbónico" -/
  gas : Bool
  /-- "adicionadas de outras substâncias" -/
  outrasSubstancias : Bool
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 1.7 (vigor 2026-05-25). Plain water only. -/
def verbaI_1_7 (a : Agua) : Bool := !a.nascenteMineralMedicinalMesa && !a.gas && !a.outrasSubstancias

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista II, verba 1.11 (vigor 2026-05-25). -/
def verbaII_1_11 (a : Agua) : Bool := (a.nascenteMineralMedicinalMesa || a.gas) && !a.outrasSubstancias

inductive Especie | espadarte | esturjao | salmao | outra
  deriving DecidableEq, Repr

inductive EstadoPeixe | fresco | refrigerado | congelado | seco | salgado | salmoura | fumado | conserva
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 1.3.1 (vigor 2026-05-25). Fish; smoked fish and roe are out, and so
are swordfish, sturgeon and salmon when dried, salted or preserved. -/
def verbaI_1_3_1 (e : Especie) (s : EstadoPeixe) (preparadoDeOvas : Bool) : Bool :=
  !preparadoDeOvas && s != .fumado && s != .conserva &&
    !(e != .outra && (s == .seco || s == .salgado))

/-- A preserve of fish or molluscs. -/
structure Conserva where
  /-- `none`: mollusc; otherwise the fish -/
  peixe : Option Especie
  /-- weight of fish or mollusc, and total weight -/
  pesoPeixeOuMolusco : Nat
  pesoTotal : Nat
  fumado : Bool
  preparadoDeOvas : Bool
  pastaDeAtumCavalaOuSardinha : Bool

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 1.3.2 (vigor 2026-05-25). More than 50 % fish or mollusc; not smoked
fish, swordfish, sturgeon, roe, nor tuna, mackerel and sardine paste. (Salmon is not excluded here.) -/
def verbaI_1_3_2 (c : Conserva) : Bool :=
  decide (2 * c.pesoPeixeOuMolusco > c.pesoTotal) && !(c.peixe.isSome && c.fumado) &&
    c.peixe != some .espadarte && c.peixe != some .esturjao && !c.preparadoDeOvas &&
    !c.pastaDeAtumCavalaOuSardinha

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista II, verba 1.2.1 (vigor 2026-05-25). "Conservas de moluscos", without more. -/
def verbaII_1_2_1 (c : Conserva) : Bool := c.peixe.isNone

inductive Publicacao
  | livro | jornal | revistaInformacaoGeral
  /-- other periodicals; `materias`: mainly scientific, educational, literary, artistic, cultural,
  recreational or sports matters -/
  | outroPeriodico (materias : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.1 (vigor 2026-05-25). Any medium, physical or electronic. -/
def verbaI_2_1 (p : Publicacao) (predominaVideoOuMusica obsceno encadernacaoPeleOuSeda : Bool) : Bool :=
  (match p with | .outroPeriodico m => m | _ => true) &&
    !predominaVideoOuMusica && !obsceno && !encadernacaoPeleOuSeda

/-- Pharmaceutical and similar products of verba 2.5. -/
inductive Farmaceutico
  /-- a) medicines and other products exclusively for therapeutic or prophylactic ends -/
  | medicamento (fimExclusivo : Bool)
  /-- b) -/
  | preservativos
  /-- c) pastes, gauze, cotton wool, plasters, for hygienic, medical or surgical use -/
  | pensosEGazes
  /-- d) medicinal plants, roots and tubers; `natural`: in the natural state -/
  | plantasMedicinais (natural : Bool)
  /-- e) glucose meters and strips, needles, syringes and pens used for diabetes -/
  | materialDiabetes
  /-- f) -/
  | higieneMenstrual
  /-- "Compreendem-se nesta verba os resguardos e fraldas." -/
  | resguardosEFraldas
  /-- active substances of the products listed -/
  | substanciaAtiva

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.5 (vigor 2026-05-25). -/
def verbaI_2_5 : Farmaceutico → Bool
  | .medicamento x => x
  | .plantasMedicinais n => n
  | _ => true

/-- Buyers named in verba 2.10. -/
inductive Adquirente210
  | associacaoHumanitaria | corpoDeBombeiros | institutoSocorrosNaufragos | sanas | inem
  | protecaoCivilMadeira | protecaoCivilAcores | municipio | entidadeIntermunicipal | outro
  deriving DecidableEq, Repr

/-- Owners of the works named in verba 2.19. -/
inductive DonoDaObra
  | autarquiaLocal
  /-- municipal company for urban rehabilitation and management, wholly held by public bodies -/
  | empresaMunicipalReabilitacao (detidaPorPublicos : Bool)
  | associacaoDeMunicipios
  | empresaPublicaEscolasSecundarias
  | bombeiros
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.18 (vigor 2026-05-25). Works on low-cost housing or housing for affordable
rent: certified, and at least 700/1000 of a building in horizontal property (the whole of any other
building or of a separate unit) given to one of those uses. `afeto` is in thousandths. -/
def verbaI_2_18 (habitacaoElegivel propriedadeHorizontal : Bool) (afeto : Nat) (certificada : Bool) : Bool :=
  habitacaoElegivel && certificada && decide (afeto ≥ if propriedadeHorizontal then 700 else 1000)

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.25 (vigor 2026-05-25). Housing built by cooperatives within social housing
policy, "designadamente" when it meets the concept of controlled-cost housing and its parameters plus
20 % (`parametros`: value and parameter), and certified. -/
def verbaI_2_25 (promotorCooperativa outroEnquadramentoSocial conceitoCustosControlados : Bool)
    (parametros : List (Nat × Nat)) (certificada : Bool) : Bool :=
  promotorCooperativa && certificada &&
    (outroEnquadramentoSocial ||
      (conceitoCustosControlados && parametros.all fun x => decide (100 * x.1 ≤ 120 * x.2)))

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.40 (vigor 2026-05-25). Solid-biomass heaters up to 50 kW and boilers up to
500 kW (in watts), in one of the two best energy classes and within the ecodesign reference values. -/
def verbaI_2_40 (caldeira : Bool) (potenciaW : Nat) (duasMelhoresClasses valoresReferencia : Bool) : Bool :=
  decide (potenciaW ≤ if caldeira then 500000 else 50000) && duasMelhoresClasses && valoresReferencia

/-- Facts for verba 2.42.1. `limitePreco` and `limiteRenda` are those of DL 97/2026 art. 2.º n.ºs 2 e 3. -/
structure Obra2421 where
  /-- `true`: to be sold for the buyer's own permanent home; `false`: exclusively for housing rental -/
  venda : Bool
  precoOuRenda : Cents
  limitePreco : Cents
  limiteRenda : Cents
  /-- start of the licensing procedure, or its equivalent -/
  iniciativa : Date
  /-- supplier and buyer jointly opted for application since 1 January 2026 -/
  opcaoConjunta : Bool
  /-- the other conditions of the special legislation (DL 97/2026 art. 10.º) -/
  condicoesEspeciais : Bool

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.42.1 (vigor 2026-05-25). Works on homes for sale or rental at a moderate
price, for tax chargeable on `e`.

Time limits from DL 97/2026 arts. 10.º n.º 7 and 18.º n.ºs 4, 5 and 7: procedure begun between 25
September 2025 and 31 December 2029; tax chargeable from 1 July 2026 (the quarter after entry into
force), or from 1 January 2026 by joint option, until 31 December 2032. -/
def verbaI_2_42_1 (e : Date) (o : Obra2421) : Bool :=
  decide (o.precoOuRenda ≤ if o.venda then o.limitePreco else o.limiteRenda) && o.condicoesEspeciais &&
    decide (20250925 ≤ o.iniciativa.key) && decide (o.iniciativa.key ≤ 20291231) &&
    decide ((if o.opcaoConjunta then 20260101 else 20260701) ≤ e.key) && decide (e.key ≤ 20321231)

/-- Contributions to farm and aquaculture production in verba 4.2; the list is not closed. -/
inductive Servico42
  | sementeiraPlantioColheita      -- a)
  | embalagemAcondicionamento      -- b)
  | armazenamento                  -- c)
  | guardaCriacaoEngorda           -- d)
  | locacaoDeMeios (finsAgricolas : Bool)  -- e)
  | assistenciaTecnica             -- f)
  | destruicaoDeNocivosETratamento -- g)
  | irrigacaoEDrenagem             -- h)
  | podaECorteDeMadeira            -- i)
  | azeitonaEmAzeite               -- j)
  | outro (contribuiParaProducao : Bool)

/-- Animal farming of verba 5.2. -/
inductive Criacao52
  | animais | avicultura | cunicultura | sericicultura | helicicultura | aquicolasEPiscicolas
  | canicultura | experienciasDeLaboratorio

/-- List I, every verba in force; the arguments are the conditions and exclusions in its text. -/
inductive VerbaI
  | v1_1_1                                  -- cereais
  | v1_1_2                                  -- arroz
  | v1_1_3                                  -- farinhas
  | v1_1_4 (recheadas : Bool)               -- massas alimentícias e pastas secas similares
  | v1_1_5                                  -- pão
  | v1_1_6                                  -- seitan, tofu, tempeh, soja texturizada
  /-- 1.2.1 to 1.2.7: meat and edible offal of cattle, pigs, sheep and goats, horses, poultry,
  domestic rabbits, game. `n` is the last number of the verba. -/
  | v1_2 (n : Fin 7) (frescaOuCongelada : Bool)
  | v1_3_1 (e : Especie) (s : EstadoPeixe) (preparadoDeOvas : Bool)
  | v1_3_2 (c : Conserva)
  | v1_3_3                                  -- moluscos, ainda que secos ou congelados
  | v1_4_1                                  -- leite e natas
  | v1_4_2                                  -- leites dietéticos
  | v1_4_3                                  -- manteiga, margarina e creme vegetal para barrar
  | v1_4_4                                  -- queijos
  | v1_4_5                                  -- iogurtes
  | v1_4_6                                  -- ovos de aves
  | v1_4_7                                  -- leites chocolatados, aromatizados, vitaminados
  /-- plant-based drinks and yoghurts; `baseListada`: made from nuts, cereals, cereal preparations,
  fruit, pulses or vegetables -/
  | v1_4_9 (semLeite baseListada : Bool)
  | v1_5_1                                  -- azeite
  | v1_5_2                                  -- banha e outras gorduras de porco
  | v1_6_1                                  -- legumes frescos, refrigerados, secos, desidratados
  | v1_6_2                                  -- legumes congelados
  | v1_6_3                                  -- legumes de vagem secos
  | v1_6_4                                  -- frutas; castanhas e frutos vermelhos congelados
  | v1_6_5                                  -- algas vivas, frescas ou secas
  | v1_7 (a : Agua)
  | v1_8                                    -- mel de abelhas e mel de cana tradicional
  | v1_9_1                                  -- sal-gema
  | v1_9_2                                  -- sal marinho
  | v1_11 (semAlcool : Bool)                -- sumos, néctares, bebidas de cereais, amêndoa, caju, avelã
  /-- dietary products for enteral nutrition, or gluten-free products for coeliac patients -/
  | v1_12
  /-- cheese-like products; `baseListada` as in 1.4.9 -/
  | v1_13 (semLeite baseListada : Bool)
  | v1_14                                   -- lactentes, fins medicinais, Reg. (UE) 609/2013
  | v2_1 (p : Publicacao) (videoOuMusica obsceno encadernacaoPeleOuSeda : Bool)
  | v2_2                                    -- contribuição para o audiovisual
  | v2_3                                    -- papel de jornal (48.01)
  | v2_5 (f : Farmaceutico)
  /-- orthopaedic and prosthetic devices, wheelchairs, corrective lenses -/
  | v2_6_aparelhos
  | v2_6_calcadoOrtopedico (receita : Bool)
  | v2_7 (renunciouAIsencao : Bool)         -- serviços médicos e sanitários (art. 12.º n.º 1 b))
  | v2_8_vestuarioMastectomia
  | v2_8_proteseCapilarOncologica (receita : Bool)
  | v2_9 (constaDaLista : Bool)             -- utensílios para pessoas com deficiência
  | v2_10 (exclusivoOuPrincipal : Bool) (a : Adquirente210)  -- socorro e salvamento
  /-- services of jurists, lawyers and solicitadores -/
  | v2_11 (desempregadoOuTrabalhador processoLaboral assistenciaJudiciaria : Bool)
  | v2_14                                   -- transporte de passageiros
  | v2_17                                   -- alojamento hoteleiro (see `alojamento217`)
  | v2_18 (habitacaoElegivel propriedadeHorizontal : Bool) (afeto : Nat) (certificada : Bool)
  | v2_19 (d : DonoDaObra) (contratadaDiretamente : Bool)
  | v2_20                                   -- parques de campismo e caravanismo
  | v2_21                                   -- portagens nas travessias do Tejo, em Lisboa
  | v2_22                                   -- limpeza das vias públicas e resíduos
  /-- rehabilitation of buildings (`edificio`), or building or rehabilitation of public collective
  facilities (`equipamentoPublico`), in an urban rehabilitation area or in operations of recognised
  national public interest; `pedidoAnterior`: operation outside the present wording by Lei 56/2023
  art. 50.º -/
  | v2_23 (reabilitacaoEdificio equipamentoPublico emARU interesseNacional pedidoAnterior : Bool)
  /-- rehabilitation contracted for the FNRE by the entities named; or under special support regimes;
  or under programmes financed by IHRU, IHM or the Azores housing department -/
  | v2_24 (contratadaParaFNRE regimeEspecialDeApoio programaApoiado : Bool)
  | v2_25 (promotorCooperativa outroEnquadramentoSocial conceitoCustosControlados : Bool)
      (parametros : List (Nat × Nat)) (certificada : Bool)
  /-- upkeep of urban housing owned by housing cooperatives and given to members -/
  | v2_26 (propriedadeDaCooperativa cedidoAMembrosEmPropriedadeColetiva : Bool)
  /-- improvement and repair of housing; labour only, see `iva227` -/
  | v2_27 (afetoAHabitacao limpezaOuEspacosVerdes piscinasCamposOuSimilares : Bool)
  | v2_28                                   -- assistência domiciliária e teleassistência
  | v2_29                                   -- cadeiras de transporte de crianças
  | v2_30                                   -- locação e reparação de bens de 2.6, 2.8 e 2.9
  | v2_31                                   -- aquisição e reparação de velocípedes
  | v2_32 (isentaPeloN13 obsceno : Bool)    -- entradas em espetáculos, exposições, jardins
  | v2_33_eletricidade (potenciaVA : Nat)   -- componente fixa das tarifas de acesso
  | v2_33_gas (baixaPressao : Bool) (consumoAnualM3 : Nat)
  /-- visits to classified buildings, or to museums meeting Lei 47/2004 art. 3.º -/
  | v2_34 (classificadoOuMuseuConforme finsLucrativos isentaPeloN13 : Bool)
  | v2_35                                   -- águas residuais tratadas
  | v2_36                                   -- reparação de aparelhos domésticos
  | v2_37 (exclusivoOuPrincipal : Bool)     -- energias alternativas; até 30-6-2025
  | v2_38 (potenciaVA : Nat)                -- eletricidade (amount in `kWhReduzidos`)
  | v2_39                                   -- transmissão em direto de espetáculos
  | v2_40 (caldeira : Bool) (potenciaW : Nat) (duasMelhoresClasses valoresReferencia : Bool)
  | v2_41                                   -- péletes e briquetes de biomassa
  | v2_42_1 (o : Obra2421)
  | v2_42_2 (abrangidoPorCIA : Bool)        -- contratos de investimento para arrendamento
  | v3_1                                    -- adubos, fertilizantes, corretivos
  | v3_2 (exclusivoOuPrincipal : Bool)      -- animais vivos para trabalho agrícola, abate, reprodução
  | v3_3                                    -- alimentação de gado, aves e outros animais
  | v3_4                                    -- produtos fitofarmacêuticos
  | v3_5                                    -- sementes, bolbos e propágulos
  | v3_6                                    -- forragens e palha
  | v3_7                                    -- plantas florestais, frutíferas e algas
  | v3_8                                    -- bagaço de azeitona, grainha, folhelho de uvas
  | v3_9                                    -- sulfatos cúprico, férrico e duplo
  | v3_10                                   -- enxofre sublimado
  | v4_1                                    -- limpeza e intervenção cultural nos povoamentos
  | v4_2 (s : Servico42)
  | v5_1_1                                  -- agricultura em geral, viticultura
  | v5_1_2                                  -- fruticultura, horticultura floral e ornamental
  | v5_1_3                                  -- cogumelos, especiarias, sementes, viveiros
  /-- `ligadaAoSolo`: connected with working the land, or land being essential to it -/
  | v5_2 (c : Criacao52) (ligadaAoSolo : Bool)
  | v5_3                                    -- apicultura
  | v5_4                                    -- silvicultura
  /-- processing by a farmer of products essentially of his own farm with the usual farm means -/
  | v5_5 (produtorAgricola produtosProprios meiosNormais : Bool)

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I (vigor 2026-05-25). The conditions written in the verba are met, for tax
chargeable on `e`. Verbas 2.37, 2.40 and 2.41 ceased on 30 June 2025. -/
def VerbaI.cumpre (e : Date) : VerbaI → Bool
  | .v1_1_4 recheadas => !recheadas
  | .v1_2 _ f => f
  | .v1_3_1 x s o => verbaI_1_3_1 x s o
  | .v1_3_2 c => verbaI_1_3_2 c
  | .v1_4_9 s b | .v1_13 s b => s && b
  | .v1_7 a => verbaI_1_7 a
  | .v1_11 s => s
  | .v2_1 p v o x => verbaI_2_1 p v o x
  | .v2_5 f => verbaI_2_5 f
  | .v2_6_calcadoOrtopedico r | .v2_8_proteseCapilarOncologica r => r
  | .v2_7 r => r
  | .v2_9 l => l
  | .v2_10 x a => x && a != .outro
  | .v2_11 t l a => (t && l) || a
  | .v2_18 h ph n c => verbaI_2_18 h ph n c
  | .v2_19 d direta => direta && (match d with
      | .empresaMunicipalReabilitacao p => p
      | .outro => false
      | _ => true)
  | .v2_23 r q aru n antigo => (r || q) && (aru || n) && !antigo
  | .v2_24 f r p => f || r || p
  | .v2_25 p o c ps cert => verbaI_2_25 p o c ps cert
  | .v2_26 p c => p && c
  | .v2_27 h l p => h && !l && !p
  | .v2_32 i o => !i && !o
  | .v2_33_eletricidade va => decide (va ≤ 3450)
  | .v2_33_gas b m => b && decide (m ≤ 10000)
  | .v2_34 m l i => m && !l && !i
  | .v2_37 x => x && decide (e.key ≤ 20250630)
  | .v3_2 x => x
  | .v2_38 va => decide (va ≤ 6900)
  | .v2_40 c w k r => verbaI_2_40 c w k r && decide (e.key ≤ 20250630)
  | .v2_41 => decide (e.key ≤ 20250630)
  | .v2_42_1 o => verbaI_2_42_1 e o
  | .v2_42_2 c => c
  | .v4_2 (.locacaoDeMeios f) => f
  | .v4_2 (.outro c) => c
  | .v5_2 _ s => s
  | .v5_5 p q m => p && q && m
  | _ => true

/-- List II, every verba in force. -/
inductive VerbaII
  | v1_2_1 (c : Conserva)
  /-- alheiras: bread-based, in animal or synthetic casing, smoked -/
  | v1_3_3 (baseDePao fumagem : Bool)
  | v1_5_3 (diretamenteComestivel : Bool)   -- óleos vegetais e suas misturas
  | v1_8                                    -- refeições prontas a consumir, take-away ou ao domicílio
  | v1_10                                   -- vinhos comuns
  | v1_11 (a : Agua)
  | v1_12 (semAcucarAdicionado : Bool)      -- flocos prensados simples de cereais e leguminosas
  /-- coloured and marked diesel, sold in the legal conditions and for the legal ends -/
  | v2_3_gasoleoMarcado (condicoesLegais : Bool)
  | v2_3_fueloleo                           -- fuelóleo e respetivas misturas
  | v2_5_alfaias                            -- utensílios e alfaias, silos, motocultivadores, bombas
  | v2_5_trator (classificadoNoLivrete : Bool)
  | v2_5_outraMaquina (exclusivaOuPrincipalmenteAgricola : Bool)
  | v2_7                                    -- instrumentos musicais
  | v3_1 (bebidaAlcoolicaOuRefrigerante : Bool)  -- serviços de alimentação e bebidas

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista II (vigor 2026-05-25). The conditions written in the verba are met. -/
def VerbaII.cumpre : VerbaII → Bool
  | .v1_2_1 c => verbaII_1_2_1 c
  | .v1_3_3 p f => p && f
  | .v1_5_3 d => d
  | .v1_11 a => verbaII_1_11 a
  | .v1_12 s => s
  | .v2_3_gasoleoMarcado c => c
  | .v2_5_trator l => l
  | .v2_5_outraMaquina x => x
  | .v3_1 b => !b
  | _ => true

/-- Which list prevails when a supply meets a verba of each; the Code does not say. -/
inductive Precedencia | listaI | listaII
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. Listas I e II (vigor 2026-05-25). Rate class of a supply chargeable on `e`, from the verbas whose
description it fits: list I, list II, or neither (normal rate). -/
def classe (pr : Precedencia) (e : Date) (i : List VerbaI) (ii : List VerbaII) : Category :=
  let a := i.any (VerbaI.cumpre e)
  let b := ii.any VerbaII.cumpre
  match pr with
  | .listaI => if a then .listI else if b then .listII else .other
  | .listaII => if b then .listII else if a then .listI else .other

/-- Water never meets both lists: plain water pays the reduced rate, spring, mineral or sparkling
water the intermediate one, and water with other substances the normal one. -/
theorem agua_classe (pr : Precedencia) (e : Date) (a : Agua) :
    classe pr e [.v1_7 a] [.v1_11 a] =
      if a.outrasSubstancias then .other
      else if a.nascenteMineralMedicinalMesa || a.gas then .listII else .listI := by
  obtain ⟨n, g, o⟩ := a
  cases pr <;> cases n <;> cases g <;> cases o <;> rfl

/-- FINDING: a plain mollusc preserve (no roe, no fish paste) with more than half its weight in
mollusc is in both lists, so its rate is 6 % or 13 % depending on which verba prevails. Up to half,
only list II applies. -/
theorem conserva_molusco_nas_duas_listas (e : Date) (c : Conserva) (hm : c.peixe = none)
    (ho : c.preparadoDeOvas = false) (hp : c.pastaDeAtumCavalaOuSardinha = false) :
    (2 * c.pesoPeixeOuMolusco > c.pesoTotal →
      rateOf mainland (classe .listaI e [.v1_3_2 c] [.v1_2_1 c]) = 6000 ∧
      rateOf mainland (classe .listaII e [.v1_3_2 c] [.v1_2_1 c]) = 13000) ∧
    (2 * c.pesoPeixeOuMolusco ≤ c.pesoTotal → ∀ pr, classe pr e [.v1_3_2 c] [.v1_2_1 c] = .listII) := by
  have hII : verbaII_1_2_1 c = true := by simp [verbaII_1_2_1, hm]
  constructor
  · intro h
    have hI : verbaI_1_3_2 c = true := by simp [verbaI_1_3_2, hm, ho, hp, h]
    simp [classe, VerbaI.cumpre, VerbaII.cumpre, hI, hII, rateOf, mainland]
  · intro h pr
    have hI : verbaI_1_3_2 c = false := by
      have : ¬ (2 * c.pesoPeixeOuMolusco > c.pesoTotal) := by omega
      simp [verbaI_1_3_2, this]
    cases pr <;> simp [classe, VerbaI.cumpre, VerbaII.cumpre, hI, hII]

/-! ### Verbas with an amount: 2.17, 2.27, 2.38 -/

/-- What a hotel price covers. -/
inductive Pensao
  /-- lodging, with breakfast if it is not invoiced apart -/
  | alojamento
  | meiaPensao
  | pensaoCompleta
  deriving DecidableEq, Repr

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.17 (vigor 2026-05-25). Part of the price that counts as lodging and pays the
reduced rate, times 4: all of it, three quarters of half board, half of full board. -/
def alojamento217 (p : Pensao) (preco : Cents) : Cents :=
  match p with
  | .alojamento => 4 * preco
  | .meiaPensao => 3 * preco
  | .pensaoCompleta => 2 * preco

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.27 (vigor 2026-05-25). VAT (10⁻⁵ cent) on housing works that qualify, from the value of
the labour and of the materials: reduced rate on everything if the materials are at most 20 % of the
whole service, otherwise on the labour only. -/
def iva227 (t : RateTable) (maoDeObra materiais : Cents) : Int :=
  if 100 * materiais ≤ 20 * (maoDeObra + materiais) then (maoDeObra + materiais) * t.reduced
  else maoDeObra * t.reduced + materiais * t.normal

/-- Cliff at 20 %: with materials `m` and labour exactly four times as much, charging one cent less
for the labour raises the VAT. -/
theorem menos_mao_de_obra_mais_imposto (m : Cents) (hm : 1 ≤ m) :
    iva227 mainland (4 * m) m < iva227 mainland (4 * m - 1) m := by
  unfold iva227 mainland
  rw [if_pos (by omegaC), if_neg (by omegaC)]
  simp only
  omegaC

/-- Source: DL 102/2008 [anexo4] art. Listas I e II, lista I, verba 2.38 (vigor 2026-05-25). Electricity (kWh times 30) at the reduced rate in a billing
period of `dias` days: up to 200 kWh per 30 days, 300 for households of five or more; nothing above
6,90 kVA. The fixed components are never included. -/
def kWhReduzidos (potenciaVA pessoas : Nat) (consumoDaFamilia : Bool) (kWh dias : Nat) : Nat :=
  if potenciaVA ≤ 6900 then
    min (30 * kWh) ((if consumoDaFamilia = true ∧ 5 ≤ pessoas then 300 else 200) * dias)
  else 0

end Law.Acts.DL_102_2008.P002
