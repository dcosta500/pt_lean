import Law.Common
import Law.Prazos.Counting

/-!
# RGICSF (DL 298/1992), arts. 138-I to 138-AI: capital buffers and resolution plans

## Articles formalized
* Countercyclical buffer: 138-I (quarterly disclosure), 138-J (recognition above 2,5 %), 138-K (rates for
  third countries), 138-L (institution-specific weighted average), 138-M (date of application).
* Systemic buffers: 138-P (G-SII), 138-R (O-SII), 138-S (cap for subsidiaries; G-SII with O-SII), 138-T (notices and
  annual review), 138-U (systemic risk buffer), 138-V and 138-W (notice, opinion, authorisation), 138-X (sum).
* 138-AD (capital conservation plan), 138-AE (resolution plan), 138-AF (group resolution plan), 138-AI (simplified
  obligations).

## Modelling choices and readings
* Rates are milli-percent of the "montante total das posições em risco" (2,5 % = 2500). Money is in cents.
  Months are counted by `Law.Prazos.addMonths`, business days by a calendar parameter `Cal`.
* Judgments ("motivos razoáveis", "circunstâncias excecionais", "efeitos adversos desproporcionados", "prazo
  adequado", …) are `Bool` inputs. Lists of mandatory contents are functions of the letter of the alínea.
* A rate set for the first time above zero is an increase from 0, as 138-K n.º 4 c) says.
* 138-K n.º 2, "exceto se essa percentagem de reserva ultrapassar 2,5 %": "essa percentagem" may be the rate the
  Banco de Portugal sets or the level set by the third country (`excecaoPelaPropria`).
* 138-L n.º 3: "uma autoridade designada de um Estado-Membro" may or may not include the Banco de Portugal's own rate
  for Portugal (`incluiPortugal`); n.ºs 3 and 4 may or may not yield to a rate set under 138-K (`prevaleceK`).
  A jurisdiction with no rate counts as 0.
* 138-U n.º 5 b): "bianualmente" may mean twice a year or every two years (`MesesBianual`).
* 138-U n.º 3: alínea f) covers subsets of the Portuguese sectors of b); subsets in another Member State are treated
  like the sectors of d). For third countries alínea e) has no limit.
* 138-V n.º 6 ("exclusivamente pelo disposto nos números anteriores") is read as releasing a decrease or an unchanged
  rate from n.ºs 7 to 12 and from 138-W. 138-V n.º 8 excludes recognised rates "para efeitos do número anterior", that
  is n.º 7; whether also from the lower limit of n.º 9 is `excluiTambemN9`.
* 138-AD n.º 2: "até um máximo de 10 dias úteis" is the total period, not an addition to the 5 days.
* Periods: art. 12-A n.º 1 (vigor 2022-12-10) says «Salvo norma especial em contrário, os prazos
  estabelecidos no presente diploma são contínuos, sem prejuízo do disposto no número seguinte». The
  120 and the 30 days of 138-AF n.ºs 3 and 10 are therefore calendar days, and so are the six weeks
  of 138-V n.º 11; the «dias úteis» of 138-AD are the special rule. The end of the 120 days, of the
  30 days and of the six weeks moves from a Sunday or holiday to the next open day (Código Civil 279
  e)). A minimum notice in months (138-T n.º 3, 138-V n.º 7) counts back from the publication
  (`Law.Prazos.mesesAntes`), and nothing moves. The dates from which a rate applies do not move
  either.
* Intervals between reviews (`revisaoAnualT`, `manutencaoConformeR`, `revisaoEmDiaU`, `deveReverAE`
  for 138-AE n.º 6 a) and `deveReverAF` for 138-AF n.º 16 a)): they say how often a review takes
  place, and are not a period for one act, so an end on a Sunday or holiday does not move. In the
  other reading each interval is a period, and a review that falls due on a Sunday or holiday can be
  made on the next open day (Código Civil 279 e): «O prazo que termine em domingo ou dia feriado
  transfere-se para o primeiro dia útil»).
* Art. 12-A n.ºs 2 and 3 (interruption of the periods «de 30 dias ou de um mês» for the exercise
  of powers of the Banco de Portugal) do not reach the 30 days of 138-AF n.º 10, which are the
  EBA's.
* 138-AF n.º 10 does not say when the 30 days start, so that date is an input.
* 138-AF n.º 10: without a decision of the EBA, the Banco de Portugal's own decision applies
  «no caso previsto no n.º 7» or «no n.º 8», so only when the 120 days of n.º 3 are also over.
* 138-AF, joint decision: it is an agreement between authorities, not an answer, so one from before
  the transmission counts; the other reading takes only those «no prazo de 120 dias a contar da data
  de transmissão». One taken after assistance was asked for is applied (n.º 13 a)); in the other
  reading of n.º 9 («aguarda pela decisão e decide em conformidade») the EBA's decision is awaited
  all the same, as 56-A n.º 7 provides for significant branches.

## Findings
* `so_alavancagem_aprova_plano_inerte` (138-AD): depends on the reading. N.º 1 also requires a plan
  from an institution that fails only «o requisito de reserva para rácio de alavancagem», but n.º 4
  approves the plan if it allows the institution to «satisfazer o requisito combinado de reservas
  num prazo adequado».
  - n.º 4 is the only approval test, and the combined requirement does not include the leverage
    buffer (138-AA n.ºs 8 and 10 treat the two separately): a plan that leaves the leverage breach
    untouched passes, and the measures of n.º 5 are not available. 138-AA n.º 8, 138-AB n.º 5 and
    138-AC n.º 3 extend their rules to the leverage buffer; nothing does so for 138-AD n.ºs 3 c)
    and 4. The general powers of 116-C remain;
  - n.º 4 is read with n.º 1, where the plan answers «o incumprimento desses requisitos»: the plan
    is then assessed also for the leverage buffer that was failed. No defect.

## Observations (not claimed as errors)
* `soma_apanha_o_que_os_outros_nao`: an O-SII buffer and a systemic buffer that need no authorisation separately may need
  it together (138-X n.º 5). `gsii_quinta_subcategoria`: a G-SII in the fifth subcategory holds at least 3 %, so there any
  systemic buffer above 2 % needs authorisation.
* `leituras_excecaoK`, `excecaoK_acima_de_L4`, `excecaoK_deslocada`: effect of the readings of 138-K n.º 2 and 138-L.
* `leituras_L3_portugal`: the two readings of 138-L n.º 3 differ only if the rate for Portugal exceeds 2,5 % (138-G n.º 3).
* `tres_regimes`, `sobreposicao_V7_V9`: for an increase without recognised rates exactly one of one-month notice,
  opinion and authorisation applies; a recognised rate can bring the notice and the opinion together.
* `revisao_anual_e_bianual`: a review every twelve months satisfies one reading of "bianualmente" and not the other.
* `c_absorvida`, `limiar_pib_pequeno`: in 138-AI n.º 2, c) adds nothing to b) if GDP is at least 150 000 000 000 €.
* `grupo_sem_revisao_apos_resolucao`: 138-AF n.º 16 has no counterpart of 138-AE n.º 6 d).

## Left out
* 138-U n.º 2: the formula is missing from the database ("ver documento original"). The amount of the buffer is not
  computed.
* 138-I n.º 2 (coordination of dates), 138-L n.º 6 (duty to indicate location), 138-AE n.ºs 2, 8, 9, 12, 138-AF n.ºs 1, 2, 4
  to 6, 14, 15, 138-AI n.ºs 3, 6 and 7: consultation, criteria, content and exchange of information with no condition to decide.
-/

namespace Law.Acts.DL_298_1992.P004
open Law Law.Date Law.Prazos

/-- `omega` after unfolding the abbreviations `Rate` and `Cents`, which `omega` does not see through. -/
macro "omega!" : tactic => `(tactic| ((try simp only [Law.Rate, Law.Cents] at *) <;> omega))

/-- 2,5 % of the total risk exposure amount, the limit used by articles 138-J to 138-L. -/
def limite25 : Rate := 2500

/-! ## Countercyclical buffer: disclosure, recognition, third countries -/

/-- Source: DL 298/1992 [corpo] art. 138-I n.º 1 (vigor 2022-12-10). Is the element of this alínea mandatory in the
quarterly disclosure made on `divulgacao`, when the rate goes from `anterior` to `nova` applicable from `aplicacao`?
a) rate, b) credit-to-GDP ratio and deviation, c) buffer guide, d) justification: always. e) date of application: on an
increase. f) exceptional circumstances: on an increase applicable less than 12 months after the disclosure.
g) indicative period without increases, with reasons: on a reduction. -/
def exigidoI (anterior nova : Rate) (divulgacao aplicacao : Date) (alinea : Char) : Bool :=
  match alinea with
  | 'a' | 'b' | 'c' | 'd' => true
  | 'e' => decide (nova > anterior)
  | 'f' => decide (nova > anterior) && decide (aplicacao < addMonths divulgacao 12)
  | 'g' => decide (nova < anterior)
  | _ => false

/-- Source: DL 298/1992 [corpo] art. 138-I n.º 1 (vigor 2022-12-10). "Trimestralmente": there is at least one disclosure
in quarter `trimestre` (1 to 4) of year `ano`. -/
def divulgouNoTrimestre (divulgacoes : List Date) (ano trimestre : Nat) : Bool :=
  divulgacoes.any fun t => t.y == ano && (t.m + 2) / 3 == trimestre

/-- Source: DL 298/1992 [corpo] art. 138-I n.º 3 (vigor 2022-12-10). The European Systemic Risk Board is notified of any
change in the quarterly decisions on the rate or in the information of n.º 1. -/
def notificaCersI (mudouDecisao mudouInformacao : Bool) : Bool := mudouDecisao || mudouInformacao

/-- Who set a countercyclical rate that the Banco de Portugal is asked to recognise (138-J n.º 1). -/
inductive AutorJ
  | autoridadeDesignadaEM      -- "autoridade designada num Estado-Membro da União Europeia"
  | autoridadePaisTerceiro     -- "autoridade competente de um país terceiro com essa responsabilidade"
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-J n.º 1 (vigor 1900-01-01). The Banco de Portugal may recognise a rate above 2,5 %
set by the responsible authority of a Member State or of a third country. -/
def podeReconhecerJ (autor : AutorJ) (taxa : Rate) : Bool :=
  decide (autor ≠ .outra) && decide (taxa > limite25)

/-- Source: DL 298/1992 [corpo] art. 138-J n.º 2 (vigor 1900-01-01). Mandatory elements of the disclosure of the recognition:
a) rate and b) State always; c) date of application on an increase; d) exceptional circumstances if that date is less than
12 months after the disclosure. -/
def exigidoJ (anterior nova : Rate) (divulgacao aplicacao : Date) (alinea : Char) : Bool :=
  match alinea with
  | 'a' | 'b' => true
  | 'c' => decide (nova > anterior)
  | 'd' => decide (nova > anterior) && decide (aplicacao < addMonths divulgacao 12)
  | _ => false

/-- Source: DL 298/1992 [corpo] art. 138-K n.º 1 (vigor 1900-01-01). When the Banco de Portugal may set the rate for a third
country: a) its authority has not set and published one (`none`), or b) it has, but there are reasonable grounds to
consider it insufficient. -/
def podeDeterminarK (taxaTerceiro : Option Rate) (motivosInsuficiencia : Bool) : Bool :=
  match taxaTerceiro with
  | none => true
  | some _ => motivosInsuficiencia

/-- Source: DL 298/1992 [corpo] art. 138-K n.ºs 1 b), 2 (vigor 1900-01-01). May the Banco de Portugal set `propria`? In case b) it
must be a different rate, and not below the third-country level, except if "essa percentagem de reserva" exceeds 2,5 %:
the rate being set (`excecaoPelaPropria = true`) or the third-country level (`false`). -/
def admissivelK (excecaoPelaPropria : Bool) (taxaTerceiro : Option Rate) (motivosInsuficiencia : Bool)
    (propria : Rate) : Bool :=
  podeDeterminarK taxaTerceiro motivosInsuficiencia && decide (0 ≤ propria) &&
  match taxaTerceiro with
  | none => true
  | some t => decide (propria ≠ t) &&
      (decide (t ≤ propria) || decide ((if excecaoPelaPropria then propria else t) > limite25))

/-- Source: DL 298/1992 [corpo] art. 138-K n.º 3 (vigor 1900-01-01). Date from which an increase set by the Banco de Portugal
applies: 12 months after the disclosure, unless it fixes an earlier date (`antecipada`) on duly reasoned exceptional
circumstances. -/
def aplicacaoK (divulgacao : Date) (antecipada : Option Date) (circunstanciasExcecionais : Bool) : Date :=
  let regra := addMonths divulgacao 12
  match antecipada with
  | some d => if circunstanciasExcecionais && decide (d < regra) then d else regra
  | none => regra

/-- Source: DL 298/1992 [corpo] art. 138-K n.º 4 (vigor 1900-01-01). Mandatory elements of the disclosure of a third-country
rate: a) rate and country, b) justification: always. c) date of application: if set above zero for the first time or
increased. d) exceptional circumstances: if that date is less than 12 months after the disclosure. -/
def exigidoK (anterior nova : Rate) (divulgacao aplicacao : Date) (alinea : Char) : Bool :=
  match alinea with
  | 'a' | 'b' => true
  | 'c' => decide (nova > anterior)
  | 'd' => decide (nova > anterior) && decide (aplicacao < addMonths divulgacao 12)
  | _ => false

/-- The readings of 138-K n.º 2 differ exactly when the third-country level exceeds 2,5 % and the Banco de Portugal sets a lower
rate that does not: only the second reading allows it. -/
theorem leituras_excecaoK (t p : Rate) (hp : 0 ≤ p) :
    admissivelK true (some t) true p ≠ admissivelK false (some t) true p ↔ t > 2500 ∧ p ≤ 2500 := by
  simp only [admissivelK, podeDeterminarK, limite25]
  by_cases h1 : t > 2500 <;> by_cases h2 : p > 2500 <;> by_cases h3 : t ≤ p <;>
    by_cases h4 : p = t <;> simp [h1, h2, h3, h4] <;> omega!

/-! ## Institution-specific countercyclical rate -/

/-- Where the credit exposures are located. -/
inductive Jurisdicao
  | portugal | outroEstadoMembro | paisTerceiro
  deriving DecidableEq, Repr

/-- The countercyclical rates of one jurisdiction: the one set by its authority (for Portugal, the Banco de Portugal), whether
the Banco de Portugal recognised it under 138-J, and the one it set itself under 138-K (third countries only). -/
structure TaxaLocal where
  jurisdicao : Jurisdicao
  fixada : Option Rate
  reconhecidaJ : Bool
  determinadaK : Option Rate
  deriving Repr

/-- Source: DL 298/1992 [corpo] art. 138-L n.ºs 3, 4 (vigor 1900-01-01). A rate above 2,5 % set by the authority of a Member State
or third country counts in full if recognised under 138-J; otherwise 2,5 % applies. Rates up to 2,5 % count as set. -/
def limitadaL (fixada : Rate) (reconhecida : Bool) : Rate :=
  if fixada > limite25 && !reconhecida then limite25 else fixada

/-- Source: DL 298/1992 [corpo] art. 138-L n.ºs 1, 3, 4 (vigor 1900-01-01). Rate applied to the exposures of a jurisdiction:
the rate in force there, limited by n.ºs 3 and 4, or the one set under 138-K. `incluiPortugal`: n.º 3 also covers the rate for
Portugal. `prevaleceK`: a rate set under 138-K displaces n.ºs 3 and 4; otherwise it gives way to them when the third-country
level exceeds 2,5 %. -/
def taxaAplicavelL (incluiPortugal prevaleceK : Bool) (j : TaxaLocal) : Rate :=
  let local_ : Rate := match j.fixada with
    | none => 0
    | some r => if j.jurisdicao = .portugal && !incluiPortugal then r else limitadaL r j.reconhecidaJ
  match j.jurisdicao, j.determinadaK with
  | .paisTerceiro, some k =>
      if !prevaleceK && decide (j.fixada.getD 0 > limite25) then local_ else k
  | _, _ => local_

/-- A credit exposure, for 138-L n.º 5. -/
structure PosicaoCredito where
  classeArt112aAf : Bool          -- class of CRR article 112, a) to f)
  carteiraNegociacao : Bool
  titularizacao : Bool
  requisitosTituloII : Bool       -- own funds for credit risk, CRR part III title II
  requisitosEspecificoOuIncumprimento : Bool  -- specific risk (title IV ch. II) or default and migration risk (ch. V)
  requisitosTitularizacao : Bool  -- CRR part III title II chapter V
  deriving Repr

/-- Source: DL 298/1992 [corpo] art. 138-L n.º 5 (vigor 1900-01-01). Relevant credit exposures: every class except a) to f) of CRR
article 112, if subject to a) credit risk requirements, b) in the trading book, specific or incremental default and
migration risk requirements, or c) for a securitisation, the securitisation requirements. -/
def relevanteL (p : PosicaoCredito) : Bool :=
  !p.classeArt112aAf &&
  (p.requisitosTituloII || (p.carteiraNegociacao && p.requisitosEspecificoOuIncumprimento) ||
   (p.titularizacao && p.requisitosTitularizacao))

/-- Sum of the own funds requirements for credit risk over the relevant exposures, by jurisdiction `(rate, requirement)`. -/
def totalRequisitos : List (Rate × Cents) → Int
  | [] => 0
  | (_, k) :: l => k + totalRequisitos l

/-- Sum of each applicable rate times the requirement of its jurisdiction. -/
def somaPonderada : List (Rate × Cents) → Int
  | [] => 0
  | (r, k) :: l => r * k + somaPonderada l

/-- Source: DL 298/1992 [corpo] art. 138-L n.ºs 1, 2 (vigor 1900-01-01). Institution-specific rate: average of the applicable
rates weighted by the requirements for the relevant exposures of each jurisdiction over the total. Exact fraction
(numerator in milli-percent times cents, denominator in cents). -/
def taxaEspecificaL (incluiPortugal prevaleceK : Bool) (posicoes : List (TaxaLocal × Cents)) : Int × Int :=
  let l := posicoes.map fun p => (taxaAplicavelL incluiPortugal prevaleceK p.1, p.2)
  (somaPonderada l, totalRequisitos l)

theorem media_entre_extremos (l : List (Rate × Cents)) (a b : Rate)
    (h : ∀ p ∈ l, a ≤ p.1 ∧ p.1 ≤ b ∧ 0 ≤ p.2) :
    a * totalRequisitos l ≤ somaPonderada l ∧ somaPonderada l ≤ b * totalRequisitos l := by
  induction l with
  | nil => simp [totalRequisitos, somaPonderada]
  | cons p l ih =>
    obtain ⟨r, k⟩ := p
    have h0 := h (r, k) (by simp)
    have ih' := ih (fun q hq => h q (by simp [hq]))
    have h1 : a * k ≤ r * k := Int.mul_le_mul_of_nonneg_right h0.1 h0.2.2
    have h2 : r * k ≤ b * k := Int.mul_le_mul_of_nonneg_right h0.2.1 h0.2.2
    simp only [totalRequisitos, somaPonderada, Int.mul_add]
    omega!

/-- The specific rate exceeds 2,5 % only through a recognised rate (138-J), a rate set for a third country (138-K) or the rate
for Portugal (138-G n.º 3): without any of them above 2,5 %, the average stays at or below it. -/
theorem especifica_ate_25 (iP pK : Bool) (l : List (TaxaLocal × Cents))
    (h : ∀ p ∈ l, 0 ≤ p.2 ∧ p.1.reconhecidaJ = false ∧ p.1.determinadaK.getD 0 ≤ 2500 ∧
      (p.1.jurisdicao = .portugal → p.1.fixada.getD 0 ≤ 2500)) :
    (taxaEspecificaL iP pK l).1 ≤ 2500 * (taxaEspecificaL iP pK l).2 := by
  have key : ∀ p ∈ l, taxaAplicavelL iP pK p.1 ≤ 2500 := by
    intro p hp
    obtain ⟨_, hr, hk, hpt⟩ := h p hp
    obtain ⟨⟨j, f, r, k⟩, c⟩ := p
    simp only at hr hk hpt
    subst hr
    cases f <;> cases k <;> cases j <;> cases iP <;> cases pK <;>
      simp_all [taxaAplicavelL, limitadaL, limite25] <;> (repeat' split) <;> omega!
  unfold taxaEspecificaL
  induction l with
  | nil => simp [somaPonderada, totalRequisitos]
  | cons p l ih =>
    have ih' := ih (fun q hq => h q (by simp [hq])) (fun q hq => key q (by simp [hq]))
    have h1 := Int.mul_le_mul_of_nonneg_right (key p (by simp)) (h p (by simp)).1
    simp only [List.map, somaPonderada, totalRequisitos, Int.mul_add] at ih' ⊢
    omega!

/-- The two readings of 138-L n.º 3 differ exactly when the rate for Portugal exceeds 2,5 % and has not been "recognised": then
the literal reading would bring it back to 2,5 %. -/
theorem leituras_L3_portugal (pK : Bool) (j : TaxaLocal) :
    taxaAplicavelL true pK j ≠ taxaAplicavelL false pK j ↔
      j.jurisdicao = .portugal ∧ j.reconhecidaJ = false ∧ j.fixada.getD 0 > 2500 := by
  obtain ⟨q, f, r, k⟩ := j
  cases f <;> cases k <;> cases q <;> cases r <;> cases pK <;>
    simp [taxaAplicavelL, limitadaL, limite25] <;> omega!

/-- If "essa percentagem" in 138-K n.º 2 is the rate being set, the exception only allows rates above the 2,5 % that 138-L n.º 4
would apply anyway to an unrecognised third-country rate. -/
theorem excecaoK_acima_de_L4 (t p : Rate) (h : admissivelK true (some t) true p = true) (hlt : p < t) :
    limitadaL t false < p := by
  simp only [admissivelK, podeDeterminarK, limite25] at h
  simp at h
  have : p > 2500 := by omega!
  have : t > 2500 := by omega!
  simp [limitadaL, limite25, *]

/-- If 138-L n.ºs 3 and 4 were applied literally even where the Banco de Portugal has set its own rate, a rate set under the exception
of 138-K n.º 2 would have no effect whatever its value: the result depends only on the third-country rate and its recognition. -/
theorem excecaoK_deslocada (iP rec : Bool) (t p : Rate) (ht : t > 2500) :
    taxaAplicavelL iP false ⟨.paisTerceiro, some t, rec, some p⟩ = limitadaL t rec := by
  simp [taxaAplicavelL, limite25, ht]

/-- Who set the rate whose change is being applied (138-M). -/
inductive OrigemM
  | bdpOuOutroEM      -- n.º 1: Banco de Portugal (for Portugal) or designated authority of another Member State
  | paisTerceiro      -- n.ºs 2, 3: authority of a third country
  | bdpParaTerceiro   -- n.º 4: rate for a third country set (138-K) or recognised (138-J) by the Banco de Portugal
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-M n.ºs 1 to 5 (vigor 1900-01-01). Date from which a changed rate applies. `divulgacao`: date
of disclosure (for a third country, date of publication by its authority, n.º 3). `indicada`: date disclosed by the Banco de Portugal
or the designated authority (n.º 1), or that of 138-K n.º 4 c) or 138-J n.º 2 c) (n.º 4). `maisCurto`: earlier date required by the
third-country authority (n.º 2). A reduction applies immediately. `none`: the rate did not change. -/
def aplicacaoM (anterior nova : Rate) (origem : OrigemM) (divulgacao indicada : Date) (maisCurto : Option Date) :
    Option Date :=
  if nova < anterior then some divulgacao
  else if nova = anterior then none
  else match origem with
    | .bdpOuOutroEM | .bdpParaTerceiro => some indicada
    | .paisTerceiro =>
        let regra := addMonths divulgacao 12
        match maisCurto with
        | some d => if d < regra then some d else some regra
        | none => some regra

/-! ## G-SII and O-SII buffers -/

/-- Source: DL 298/1992 [corpo] art. 138-P n.º 1 a), b) (vigor 2022-12-10). Scale of G-SII rates for `n` subcategories
(0 = lowest): 1 % in the lowest, and at least 0,5 % more in each following one. -/
def EscalaP (n : Nat) (taxa : Nat → Rate) : Prop :=
  taxa 0 = 1000 ∧ ∀ k, k + 1 < n → taxa k + 500 ≤ taxa (k + 1)

/-- Source: DL 298/1992 [corpo] art. 138-P n.º 1 (vigor 2022-12-10). A G-SII meets its buffer, on a consolidated basis, if the CET1
held for it covers the rate of its subcategory on the total risk exposure amount. -/
def cumpreP (taxa : Nat → Rate) (subcategoria : Nat) (cet1Reserva exposicaoTotal : Cents) : Bool :=
  decide (exposicaoTotal * taxa subcategoria ≤ cet1Reserva * 100000)

theorem escalaP_minimo (n : Nat) (taxa : Nat → Rate) (h : EscalaP n taxa) (k : Nat) (hk : k < n) :
    1000 + 500 * (k : Int) ≤ taxa k := by
  induction k with
  | zero => have := h.1; simp [this]
  | succ k ih =>
    have h1 := ih (by omega!)
    have h2 := h.2 k hk
    have h3 : taxa k + 500 ≤ taxa (k + 1) := h2
    show (1000 : Int) + 500 * ((k + 1 : Nat) : Int) ≤ taxa (k + 1)
    have h4 : (taxa k : Int) + 500 ≤ taxa (k + 1) := h3
    have h5 : (1000 : Int) + 500 * (k : Int) ≤ taxa k := h1
    omega!

/-- Source: DL 298/1992 [corpo] art. 138-R n.ºs 1, 4 (vigor 2022-12-10). The Banco de Portugal may require an O-SII buffer of up to 3 %
of the total risk exposure amount; above 3 % only with the authorisation of the European Commission. -/
def admissivelR (taxa : Rate) (autorizacaoComissao : Bool) : Bool :=
  decide (0 ≤ taxa) && (decide (taxa ≤ 3000) || autorizacaoComissao)

/-- Source: DL 298/1992 [corpo] art. 138-R n.º 2 (vigor 2022-12-10). While it requires an O-SII buffer, the Banco de Portugal reviews it
every year (last review at `ultimaRevisao`) and ensures that it has no disproportionate adverse effects on other Member States or
the Union that create an obstacle to the internal market. -/
def manutencaoConformeR (ultimaRevisao hoje : Date) (efeitosDesproporcionados : Bool) : Bool :=
  decide (hoje ≤ addMonths ultimaRevisao 12) && !efeitosDesproporcionados

/-- Source: DL 298/1992 [corpo] art. 138-S n.º 2 (vigor 2022-12-10). A group subject on a consolidated basis to both a G-SII and an
O-SII buffer applies the higher one (0 = not subject). -/
def reservaGrupoS (gsii osii : Rate) : Rate := max gsii osii

/-- Parent of the O-SII subsidiary (138-S n.º 1). -/
inductive MaeS
  | gsii
  | osiiComReservaConsolidada   -- O-SII that is, or is led by, an EU parent institution or (mixed) financial holding, with a consolidated O-SII buffer
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-S n.º 1 (vigor 2022-12-10). Cap on the individual or sub-consolidated buffer of an O-SII
subsidiary: the lower of a) the higher of the G-SII and O-SII rates of the group plus 1 %, and b) 3 % or the rate the Commission
authorised for the group (138-R n.º 4). `none`: this article sets no cap. It is without prejudice to 138-R and to the systemic
risk buffer, which is not counted here. -/
def tetoFilialS (mae : MaeS) (gsiiGrupo osiiGrupo : Rate) (autorizadaGrupo : Option Rate) : Option Rate :=
  match mae with
  | .outra => none
  | _ => some (min (reservaGrupoS gsiiGrupo osiiGrupo + 1000) (autorizadaGrupo.getD 3000))

/-- With no rate authorised by the Commission, the cap of 138-S is below the 3 % of 138-R n.º 1 exactly when the group holds
less than 2 %. -/
theorem tetoS_abaixo_de_R (mae : MaeS) (g o : Rate) (h : mae ≠ .outra) :
    (∃ t, tetoFilialS mae g o none = some t ∧ t < 3000) ↔ g < 2000 ∧ o < 2000 := by
  cases mae <;> simp [tetoFilialS, reservaGrupoS] at h ⊢ <;> omega!

/-- Source: DL 298/1992 [corpo] art. 138-T n.º 3 (vigor 2022-12-10). Notice to the European Systemic Risk Board before publishing
the decision to require an O-SII buffer: one month for 138-R n.º 1 (up to 3 %), three months for n.º 4 (above 3 %). -/
def mesesAntecedenciaT (taxa : Rate) : Nat := if taxa ≤ 3000 then 1 else 3

/-- The decision may be published on `publicacao` if the notice, on `notificacao`, was early enough,
counted back («com uma antecedência de um ou três meses relativamente à publicação»), and contains
a) grounds of effectiveness and proportionality, b) assessment of the impact on the internal market,
c) the intended rate.

Source: DL 298/1992 [corpo] art. 138-T n.º 3 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01). -/
def podePublicarT (taxa : Rate) (notificacao publicacao : Date) (fundamentos impacto percentagem : Bool) : Bool :=
  decide (notificacao ≤ mesesAntes publicacao (mesesAntecedenciaT taxa)) && fundamentos &&
    impacto && percentagem

/-- For a publication on 28 February 2026 the notice of one month is due by 28 January. -/
example : podePublicarT 3000 ⟨2026, 1, 28⟩ ⟨2026, 2, 28⟩ true true true = true ∧
    podePublicarT 3000 ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ true true true = false := by decide

/-- Information on an institution held by the Banco de Portugal (138-T). -/
inductive ItemT
  | denominacao            -- name (n.º 1 a)) and place in the list of institutions (n.º 2 a))
  | subcategoriaGSII       -- n.ºs 1 b), 2 b)
  | fundamentosReafetacao  -- reasons for moving or not moving between subcategories (n.º 1 b))
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-T n.º 1 (vigor 2022-12-10). Notified to the European Systemic Risk Board: names of the G-SII
and O-SII; for each G-SII, subcategory and reasons. -/
def notificaT (eGSII : Bool) : ItemT → Bool
  | .denominacao => true
  | .subcategoriaGSII | .fundamentosReafetacao => eGSII

/-- Source: DL 298/1992 [corpo] art. 138-T n.ºs 2, 5 (vigor 2022-12-10). Published on the website: the updated list and the subcategory of
each G-SII; the reasons for reallocation are not among them. -/
def divulgaT (eGSII : Bool) : ItemT → Bool
  | .denominacao => true
  | .subcategoriaGSII => eGSII
  | .fundamentosReafetacao => false

/-- Source: DL 298/1992 [corpo] art. 138-T n.ºs 4, 5 (vigor 2022-12-10). The identification of G-SII and O-SII and the allocation to
subcategories are reviewed every year; the result is communicated to the institutions and to the European Systemic Risk Board, and
published. -/
def revisaoAnualT (ultimaRevisao hoje : Date) (comunicadaInstituicoes comunicadaCers divulgada : Bool) : Bool :=
  decide (hoje ≤ addMonths ultimaRevisao 12) && comunicadaInstituicoes && comunicadaCers && divulgada

/-! ## Systemic risk buffer -/

/-- Source: DL 298/1992 [corpo] art. 138-U n.ºs 1, 5 a), c) (vigor 2022-12-10). The buffer may be set to prevent or reduce systemic or
macroprudential risks not covered by Regulation 575/2013 nor by the countercyclical, G-SII or O-SII buffers, if those risks may
disrupt the financial system with serious consequences for it and the national economy, and only without disproportionate adverse
effects on other Member States or the Union. -/
def podeDeterminarU (riscoCobertoPeloRegulamento riscoCobertoPorOutrasReservas consequenciasGraves
    efeitosDesproporcionados : Bool) : Bool :=
  !riscoCobertoPeloRegulamento && !riscoCobertoPorOutrasReservas && consequenciasGraves && !efeitosDesproporcionados

/-- Exposures to which a systemic buffer rate applies (138-U n.º 3 b)). -/
inductive SetorU
  | todas
  | singularesHabitacao        -- i) natural persons, secured by residential property
  | singularesOutras           -- ii) other exposures to natural persons
  | coletivasImoveisComerciais -- iii) legal persons, secured by mortgages on commercial property
  | coletivasOutras            -- iv) other exposures to legal persons
  | subconjunto                -- f) subset of one of the categories of b)
  deriving DecidableEq, Repr

/-- One rate of the systemic risk buffer; `reconhecimento`: set to recognise the rate of another Member State (138-Z). -/
structure TaxaU where
  local_ : Jurisdicao
  setor : SetorU
  taxa : Rate
  reconhecimento : Bool
  deriving Repr

/-- Source: DL 298/1992 [corpo] art. 138-U n.º 3 (vigor 2022-12-10). Permitted scope: in Portugal all exposures, the sectors of b) or
their subsets; in other Member States all exposures, or sectors only to recognise the rate set there (138-Z); in third countries,
the exposures located there. -/
def ambitoU (t : TaxaU) : Bool :=
  match t.local_ with
  | .portugal | .paisTerceiro => true
  | .outroEstadoMembro => decide (t.setor = .todas) || t.reconhecimento

/-- Source: DL 298/1992 [corpo] art. 138-U n.º 4 (vigor 2022-12-10). Rates are set in steps of 0,5 % or multiples of it (zero is a multiple). -/
def passoU (taxa : Rate) : Bool := decide (0 ≤ taxa) && decide (taxa % 500 = 0)

/-- Source: DL 298/1992 [corpo] art. 138-U n.º 9 (vigor 2022-12-10). If the buffer is based on exposures in other Member States, it is
set at the same level for all exposures located in the Union, except the rates set to recognise the one of another Member State. -/
def uniformeU (taxas : List TaxaU) : Bool :=
  let uniao := taxas.filter fun t => t.local_ ≠ .paisTerceiro && !t.reconhecimento
  !uniao.any (fun t => t.local_ = .outroEstadoMembro) || uniao.all fun a => uniao.all fun b => a.taxa == b.taxa

/-- Months between reviews under the two readings of "bianualmente". -/
inductive MesesBianual
  | duasVezesPorAno | deDoisEmDoisAnos
  deriving DecidableEq, Repr

def MesesBianual.meses : MesesBianual → Nat
  | .duasVezesPorAno => 6
  | .deDoisEmDoisAnos => 24

/-- Source: DL 298/1992 [corpo] art. 138-U n.º 5 b) (vigor 2022-12-10). The buffer "é revista pelo menos bianualmente". -/
def revisaoEmDiaU (leitura : MesesBianual) (ultimaRevisao hoje : Date) : Bool :=
  decide (hoje ≤ addMonths ultimaRevisao leitura.meses)

/-- A buffer last reviewed on 1 January 2025 and reviewed again twelve months later is late if "bianualmente" means twice a year,
and in time if it means every two years. -/
theorem revisao_anual_e_bianual :
    revisaoEmDiaU .duasVezesPorAno ⟨2025, 1, 1⟩ ⟨2026, 1, 1⟩ = false ∧
    revisaoEmDiaU .deDoisEmDoisAnos ⟨2025, 1, 1⟩ ⟨2026, 1, 1⟩ = true := by decide

/-- Consequence of not holding the systemic risk buffer. -/
inductive ConsequenciaU
  | nenhuma
  | restricoes                     -- restrictions on distributions of 138-AA n.ºs 2 to 4
  | restricoesEMedidasSuplementares -- and the Banco de Portugal may add supervisory or sanctioning measures
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-U n.ºs 7, 8 (vigor 2022-12-10). Breach brings the restrictions of 138-AA n.ºs 2 to 4; if they improve
CET1 insufficiently in the light of the systemic risk, supplementary measures may be taken. -/
def consequenciaU (cumpre melhoriaInsuficiente : Bool) : ConsequenciaU :=
  if cumpre then .nenhuma else if melhoriaInsuficiente then .restricoesEMedidasSuplementares else .restricoes

/-- A decision of the Banco de Portugal on the systemic risk buffer: the rate goes from `anterior` (0 if none) to `nova`; the
resulting combined rate is `combinadaPropria` (rates it set itself) plus `reconhecida` (rates of other Member States it recognised). -/
structure DecisaoU where
  anterior : Rate
  nova : Rate
  combinadaPropria : Rate
  reconhecida : Rate
  aplicaATodas : Bool              -- the rate applies to all exposures
  posicoesPaisesTerceiros : Bool   -- it applies to exposures in third countries
  filialDeMaeNoutroEM : Bool       -- it applies to a subsidiary whose parent is established in another Member State
  deriving Repr

def DecisaoU.aumenta (d : DecisaoU) : Bool := decide (d.nova > d.anterior)

/-- Source: DL 298/1992 [corpo] art. 138-V n.º 1 (vigor 2022-12-10). Recipients of the notice: the European Systemic Risk Board
always, before publication (a) i)), which also covers rates for third countries (a) ii)); and the authorities of the Member State of
the parent of any subsidiary affected (b)). Pair `(ESRB, authorities of the parent)`. -/
def notificaV1 (d : DecisaoU) : Bool × Bool := (true, d.filialDeMaeNoutroEM)

/-- Source: DL 298/1992 [corpo] art. 138-V n.º 2 (vigor 2022-12-10). Contents of the notice: a) risks, b) why they threaten stability,
c) effectiveness and proportionality, d) impact on the internal market, f) rates, exposures and institutions: always.
g) why it does not duplicate the O-SII buffer: if the rate applies to all exposures. e) is revoked. -/
def exigidoV2 (d : DecisaoU) (alinea : Char) : Bool :=
  match alinea with
  | 'a' | 'b' | 'c' | 'd' | 'f' => true
  | 'g' => d.aplicaATodas
  | _ => false

/-- Source: DL 298/1992 [corpo] art. 138-V n.ºs 6, 7, 8 (vigor 2022-12-10). Notice to the European Systemic Risk Board one month before
publication: combined rate up to 3 %, not counting recognised rates (n.º 8). Not for a decrease or an unchanged rate (n.º 6). -/
def avisoUmMesV7 (d : DecisaoU) : Bool := d.aumenta && decide (d.combinadaPropria ≤ 3000)

/-- Is the notice on `notificacao` early enough for publication on `publicacao`? In the case of
n.º 7, one month, counted back («com a antecedência de um mês relativamente à publicação»);
otherwise only before publication (n.º 1 a) i)).

Source: DL 298/1992 [corpo] art. 138-V n.ºs 1, 6, 7 (vigor 2022-12-10); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01). -/
def antecedenciaV (d : DecisaoU) (notificacao publicacao : Date) : Bool :=
  if avisoUmMesV7 d then decide (notificacao ≤ mesesAntes publicacao 1)
  else decide (notificacao < publicacao)

/-- Source: DL 298/1992 [corpo] art. 138-V n.ºs 6, 8, 9 (vigor 2022-12-10). Opinion of the European Commission, asked for in the notice:
combined rate above 3 % and up to 5 %. `excluiTambemN9`: recognised rates do not count for the 3 % limit here either. -/
def parecerV9 (excluiTambemN9 : Bool) (d : DecisaoU) : Bool :=
  d.aumenta && decide ((if excluiTambemN9 then d.combinadaPropria else d.combinadaPropria + d.reconhecida) > 3000) &&
  decide (d.combinadaPropria + d.reconhecida ≤ 5000)

/-- Source: DL 298/1992 [corpo] art. 138-W n.º 1 (vigor 1900-01-01). Combined rate above 5 %: besides the notice of 138-V, authorisation of
the European Commission before applying the buffer. (138-V n.º 6 read as releasing decreases and unchanged rates.) -/
def autorizacaoW (d : DecisaoU) : Bool := d.aumenta && decide (d.combinadaPropria + d.reconhecida > 5000)

/-- Source: DL 298/1992 [corpo] art. 138-W n.º 1 (vigor 1900-01-01). May the buffer be applied, as far as 138-W is concerned? -/
def podeAplicarW (d : DecisaoU) (notificada autorizada : Bool) : Bool :=
  notificada && (!autorizacaoW d || autorizada)

/-- For an increase with no recognised rate, exactly one of the three regimes applies. -/
theorem tres_regimes (x : Bool) (d : DecisaoU) (h : d.aumenta = true) (hr : d.reconhecida = 0) :
    (avisoUmMesV7 d, parecerV9 x d, autorizacaoW d) ∈
      [(true, false, false), (false, true, false), (false, false, true)] := by
  by_cases h1 : d.combinadaPropria ≤ 3000 <;> by_cases h2 : d.combinadaPropria ≤ 5000 <;>
    cases x <;> simp [avisoUmMesV7, parecerV9, autorizacaoW, h, hr, h1, h2] <;> omega!

/-- If n.º 8 is confined to n.º 7, as "para efeitos do número anterior" says, one-month notice and Commission opinion apply together
when the own rates stay within 3 % and the recognised ones take the total above 3 % and up to 5 %. If n.º 8 also governs n.º 9 they
never do. -/
theorem sobreposicao_V7_V9 (d : DecisaoU) :
    ((avisoUmMesV7 d = true ∧ parecerV9 false d = true) ↔
      d.aumenta = true ∧ d.combinadaPropria ≤ 3000 ∧
        3000 < d.combinadaPropria + d.reconhecida ∧ d.combinadaPropria + d.reconhecida ≤ 5000) ∧
    ¬(avisoUmMesV7 d = true ∧ parecerV9 true d = true) := by
  constructor
  · simp only [avisoUmMesV7, parecerV9, Bool.and_eq_true, decide_eq_true_eq]
    constructor
    · rintro ⟨⟨a, b⟩, ⟨_, c⟩, e⟩
      exact ⟨a, b, by simpa using c, e⟩
    · rintro ⟨a, b, c, e⟩
      exact ⟨⟨a, b⟩, ⟨a, by simpa using c⟩, e⟩
  · simp only [avisoUmMesV7, parecerV9, Bool.and_eq_true, decide_eq_true_eq]
    rintro ⟨⟨_, b⟩, ⟨_, c⟩, _⟩
    simp at c
    omega!

/-- State of the procedure of 138-V n.ºs 9 to 12. -/
structure ProcessoV where
  parecerPedido : Bool
  parecerNegativo : Bool
  fundamentouNaoAcolhimento : Bool
  recomendacoesPedidas : Bool       -- to the Commission and the European Systemic Risk Board, in the notice (n.º 11 a))
  recomendacoesRecebidas : Bool
  dataPedido : Date
  discordanciaAutoridadesMae : Bool -- the authorities of the parent's Member State disagree
  recomendacaoNegativaComissao : Bool
  recomendacaoNegativaCers : Bool
  remetidoABE : Bool                -- referred to the European Banking Authority
  decisaoABE : Bool                 -- which has already decided
  deriving Repr

/-- Source: DL 298/1992 [corpo] art. 138-V n.º 12 (vigor 2022-12-10). The matter may be referred to the European Banking Authority if the
authorities of the parent's Member State disagree and both recommendations are negative. -/
def podeRemeterV12 (d : DecisaoU) (p : ProcessoV) : Bool :=
  d.filialDeMaeNoutroEM && p.discordanciaAutoridadesMae && p.recomendacaoNegativaComissao && p.recomendacaoNegativaCers

/-- In the case of n.º 9, may the measure be adopted on `hoje`? The opinion must have been asked
for; a negative one does not prevent it if the reasons for not following it are given (n.º 10).
With a subsidiary of a parent in another Member State, the recommendations must have been asked for
and received, or the six weeks be over (n.º 11): not yet on their last day. A referral to the
European Banking Authority suspends the decision until it decides (n.º 12).

Source: DL 298/1992 [corpo] art. 138-V n.ºs 9 to 12 (vigor 2022-12-10); DL 47344/1966 [anexo] art.
279 c), e) (vigor 1900-01-01). -/
def podeAdotarV9 (C : Cal) (d : DecisaoU) (p : ProcessoV) (hoje : Date) : Bool :=
  p.parecerPedido && (!p.parecerNegativo || p.fundamentouNaoAcolhimento) &&
  (!d.filialDeMaeNoutroEM ||
    (p.recomendacoesPedidas &&
     (p.recomendacoesRecebidas || decide (ccEnd C p.dataPedido.toDays 42 < hoje.toDays)) &&
     (!(podeRemeterV12 d p && p.remetidoABE) || p.decisaoABE)))

/-- Recommendations asked for on 1 January 2026 and not received: the six weeks end on Thursday 12
February, and the measure can be adopted from the 13th on. -/
example :
    let decisao : DecisaoU := ⟨0, 4000, 4000, 0, false, false, true⟩
    let processo : ProcessoV :=
      ⟨true, false, false, true, false, ⟨2026, 1, 1⟩, false, false, false, false, false⟩
    podeAdotarV9 pt decisao processo ⟨2026, 2, 12⟩ = false ∧
    podeAdotarV9 pt decisao processo ⟨2026, 2, 13⟩ = true := by decide +kernel

/-- Source: DL 298/1992 [corpo] art. 138-X n.º 2 (vigor 2022-12-10). The systemic risk buffer adds to the G-SII or O-SII buffer (the higher of
the two, 138-S n.º 2). -/
def somaX (gsii osii riscoSistemico : Rate) : Rate := reservaGrupoS gsii osii + riscoSistemico

/-- Source: DL 298/1992 [corpo] art. 138-X n.º 5 (vigor 2022-12-10). If that sum exceeds 5 % for the same institution, the authorisation of
the European Commission is needed, as in 138-R n.º 4. -/
def autorizacaoX (gsii osii riscoSistemico : Rate) : Bool := decide (somaX gsii osii riscoSistemico > 5000)

/-- The sum rule catches cases in which neither 138-R nor 138-W asks for authorisation, but only if the O-SII buffer is above zero and
the systemic one above 2 %. Such cases exist. -/
theorem soma_apanha_o_que_os_outros_nao :
    (∀ o s : Rate, admissivelR o false = true → s ≤ 5000 → autorizacaoX 0 o s = true → 0 < o ∧ 2000 < s) ∧
    (admissivelR 2000 false = true ∧ autorizacaoX 0 2000 3500 = true ∧
      ∀ t p a b, autorizacaoW ⟨0, 3500, 3500, 0, t, p, a⟩ = b → b = false) := by
  constructor
  · intro o s h1 h2 h3
    simp [admissivelR, autorizacaoX, somaX, reservaGrupoS] at h1 h3
    omega!
  · refine ⟨by decide, by decide, ?_⟩
    intro t p a b h
    rw [← h]
    simp [autorizacaoW, DecisaoU.aumenta]

/-- In the fifth subcategory (138-O n.º 1 requires at least five) a G-SII holds at least 3 %, so a systemic risk buffer above 2 % always needs
the authorisation of 138-X n.º 5. -/
theorem gsii_quinta_subcategoria (n : Nat) (taxa : Nat → Rate) (h : EscalaP n taxa) (hn : 5 ≤ n) (o s : Rate)
    (hs : 2000 < s) : 3000 ≤ taxa 4 ∧ autorizacaoX (taxa 4) o s = true := by
  have h1 := escalaP_minimo n taxa h 4 (by omega!)
  have h2 : (3000 : Int) ≤ taxa 4 := by simpa using h1
  refine ⟨h2, ?_⟩
  simp [autorizacaoX, somaX, reservaGrupoS]
  omega!

/-! ## Capital conservation plan -/

/-- Situation of an institution as to the two buffers; `alavancagemAplicavel`: the leverage ratio buffer applies to it. -/
structure SituacaoAD where
  cumpreCombinado : Bool
  alavancagemAplicavel : Bool
  cumpreAlavancagem : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AD n.º 1 (vigor 2022-12-10). Who must submit a plan: whoever fails the combined buffer requirement
or, if applicable, the leverage ratio buffer requirement. -/
def devePlanoAD (s : SituacaoAD) : Bool :=
  !s.cumpreCombinado || (s.alavancagemAplicavel && !s.cumpreAlavancagem)

/-- Source: DL 298/1992 [corpo] art. 138-AD n.ºs 1, 2 (vigor 2022-12-10). Last day to submit the plan: the fifth business day after the day
the institution finds the breach (`verificacao`, a day number), or the day set by the Banco de Portugal's extension, in business
days in all, never beyond the tenth. -/
def limitePlanoAD (C : Cal) (verificacao : Nat) (alargadoPara : Option Nat) : Nat :=
  addC C.biz verificacao (match alargadoPara with
    | none => 5
    | some n => max 5 (min n 10))

/-- The extension never shortens the period nor takes it beyond ten business days. -/
theorem limitePlanoAD_entre (C : Cal) (v : Nat) (a : Option Nat) :
    addC C.biz v 5 ≤ limitePlanoAD C v a ∧ limitePlanoAD C v a ≤ addC C.biz v 10 := by
  cases a with
  | none => exact ⟨Nat.le_refl _, addC_mono_k _ _ (by omega!)⟩
  | some n => exact ⟨addC_mono_k _ _ (by omega!), addC_mono_k _ _ (by omega!)⟩

/-- Source: DL 298/1992 [corpo] art. 138-AD n.º 3 (vigor 2022-12-10). The plan contains a) estimates and forecast balance sheet, b) measures to
raise the own funds ratios, c) a dated programme to raise own funds so as to meet the combined requirement in full, and d) what
else the Banco de Portugal considers necessary (`exigeOutras`). -/
def planoCompletoAD (estimativas medidas programa outras exigeOutras : Bool) : Bool :=
  estimativas && medidas && programa && (!exigeOutras || outras)

/-- Source: DL 298/1992 [corpo] art. 138-AD n.º 4 (vigor 2022-12-10). Approval test: in the Banco de Portugal's judgment, carrying out the plan
will with reasonable probability lead to the situation `prevista` within an adequate period, and in it the combined buffer requirement
is met. The text does not mention the leverage ratio buffer. -/
def aprovaPlanoAD (prevista : SituacaoAD) : Bool := prevista.cumpreCombinado

/-- Source: DL 298/1992 [corpo] art. 138-AD n.º 5 (vigor 2022-12-10). If the plan is not approved, the Banco de Portugal must impose at least one
of: a) an increase of own funds to given levels on a given timetable, b) stricter restrictions on distributions. If it is approved,
this paragraph gives no basis for them. -/
def medidasConformesAD (aprovado aumentoFundos restricoesMaisEstritas : Bool) : Bool :=
  if aprovado then !aumentoFundos && !restricoesMaisEstritas else aumentoFundos || restricoesMaisEstritas

/-- Finding that depends on the reading. An institution that fails only the leverage ratio buffer
must submit a plan. If n.º 4 is the only approval test, a plan that changes nothing (the forecast
situation is the present one, with the leverage breach) meets it, and n.º 5 then allows no measure.
No defect if n.º 4, read with n.º 1, also asks for the requirement that was failed. -/
theorem so_alavancagem_aprova_plano_inerte (s : SituacaoAD) (h : devePlanoAD s = true)
    (hc : s.cumpreCombinado = true) :
    s.cumpreAlavancagem = false ∧ aprovaPlanoAD s = true ∧
      ∀ a b, medidasConformesAD (aprovaPlanoAD s) a b = true → a = false ∧ b = false := by
  obtain ⟨c, l, m⟩ := s
  cases c <;> cases l <;> cases m <;> simp_all [devePlanoAD, aprovaPlanoAD, medidasConformesAD]

/-! ## Resolution plans -/

/-- Source: DL 298/1992 [corpo] art. 138-AE n.ºs 1, 10 (vigor 2025-12-28). The Banco de Portugal draws up an individual resolution plan for each
institution outside a group supervised on a consolidated basis by a Member State authority. It may omit it for the caixas de crédito
agrícola mútuo associated with the Caixa Central if it considers a joint plan for them sufficient, informing the European Banking
Authority. -/
def devePlanoIndividualAE (emGrupoSupervisaoConsolidada caixaAssociadaCCCAM planoConjuntoSuficiente : Bool) : Bool :=
  !emGrupoSupervisaoConsolidada && !(caixaAssociadaCCCAM && planoConjuntoSuficiente)

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 1 (vigor 2025-12-28). Prior consultations: the resolution authorities of the places of significant
branches, so far as relevant to them, and the European Central Bank if it supervises the institution. Pair `(branches, ECB)`. -/
def consultasAE (sucursaisSignificativasRelevantes supervisaoBCE : Bool) : Bool × Bool :=
  (sucursaisSignificativasRelevantes, supervisaoBCE)

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 3 (vigor 2025-12-28). Assumptions: the plan may not rely on a) extraordinary public support other
than that of the Fundo de Resolução, b) emergency liquidity from the Banco de Portugal, c) its liquidity on non-conventional terms of
collateral, maturity or interest rate. -/
def pressupostosConformesAE (apoioPublicoForaDoFundo liquidezEmergencia liquidezNaoConvencional : Bool) : Bool :=
  !apoioPublicoForaDoFundo && !liquidezEmergencia && !liquidezNaoConvencional

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 4 (vigor 2025-12-28). Is the element of this alínea mandatory in the plan? a) to p) and r) always;
q) transition period for the subordination amounts and s) opinions of the institution only "se aplicável". Elements are given "sempre que
possível e adequado" in figures. -/
def exigidoAE4 (periodoTransicao opinioesExpressas : Bool) (alinea : Char) : Bool :=
  match alinea with
  | 'q' => periodoTransicao
  | 's' => opinioesExpressas
  | 'a' | 'b' | 'c' | 'd' | 'e' | 'f' | 'g' | 'h' | 'i' | 'j' | 'k' | 'l' | 'm' | 'n' | 'o' | 'p' | 'r' => true
  | _ => false

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 5 (vigor 2025-12-28). Of the elements of n.º 4, only the summary of a) must be sent to the
institution under this paragraph. -/
def transmitidoInstituicaoAE5 (alinea : Char) : Bool := alinea == 'a'

/-- Facts since the last review of a plan. -/
structure FactosRevisao where
  eventoRelevante : Bool         -- organisation, operational structure, business model or finances, with relevant impact
  pressupostosAlterados : Bool   -- change in the assumptions, with relevant impact
  medidasOuConversao : Bool      -- resolution measures applied, or write-down or conversion powers (145-I) used
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 6 (vigor 2025-12-28). Must the plan be reviewed by `hoje`? a) if the maximum interval since the last
review is reached (12 months, or the longer one allowed by 138-AI n.º 1 b)), b) after a relevant event, c) on a relevant change of
assumptions, d) after resolution measures or write-down or conversion powers. -/
def deveReverAE (intervaloMeses : Nat) (ultima hoje : Date) (f : FactosRevisao) : Bool :=
  decide (addMonths ultima intervaloMeses ≤ hoje) || f.eventoRelevante || f.pressupostosAlterados || f.medidasOuConversao

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 7 (vigor 2025-12-28). The institution reports at once to the Banco de Portugal any event that requires
review under n.º 6 b). -/
def deveComunicarEventoAE (f : FactosRevisao) : Bool := f.eventoRelevante

/-- Source: DL 298/1992 [corpo] art. 138-AE n.º 11 (vigor 2025-12-28); DL 298/1992 [corpo] art. 138-AF n.º 17 (vigor 2022-12-10). The plan is
communicated to the Comissão do Mercado de Valores Mobiliários if the institution (or an entity of the group) engages in financial
intermediation or issues instruments admitted to trading on a regulated market. -/
def comunicaCMVM (intermediacaoFinanceira emiteAdmitidosRegulamentado : Bool) : Bool :=
  intermediacaoFinanceira || emiteAdmitidosRegulamentado

/-- Source: DL 298/1992 [corpo] art. 138-AF n.º 16 (vigor 2022-12-10). Review of the group plan: at least every year (or the interval of 138-AI
n.º 1 b)), after a relevant event in the group or an entity of it, or on a relevant change of assumptions. -/
def deveReverAF (intervaloMeses : Nat) (ultima hoje : Date) (f : FactosRevisao) : Bool :=
  decide (addMonths ultima intervaloMeses ≤ hoje) || f.eventoRelevante || f.pressupostosAlterados

/-- The triggers differ only where resolution measures or conversion powers are the sole reason for review: an individual plan must then be
reviewed, a group plan need not be on that ground alone. -/
theorem grupo_sem_revisao_apos_resolucao (n : Nat) (u h : Date) (f : FactosRevisao) :
    deveReverAE n u h f ≠ deveReverAF n u h f ↔ f.medidasOuConversao = true ∧ deveReverAF n u h f = false := by
  unfold deveReverAE deveReverAF
  cases decide (addMonths u n ≤ h) <;> cases f.eventoRelevante <;> cases f.pressupostosAlterados <;>
    cases f.medidasOuConversao <;> simp

/-- Capacity in which the Banco de Portugal takes part in the procedure of 138-AF. -/
inductive PapelAF
  | autoridadeDoGrupo | autoridadeDeFilial
  deriving DecidableEq, Repr

/-- Course of the joint decision on the group resolution plan. -/
structure ProcessoAF where
  transmissao : Date              -- the group-level authority sends the information needed for the plan (n.º 3)
  decisaoConjunta : Option Date
  pedidoABE : Option Date         -- a resolution authority asks for the assistance of the European Banking Authority (n.º 9)
  oposicaoOrcamental : Bool       -- that assistance was validly opposed for its impact on the national budget (n.º 11)
  inicioPrazoABE : Date           -- start of the 30 days of n.º 10, which the text does not define
  decisaoABE : Option Date
  bdpDiscorda : Bool              -- the Banco de Portugal disagrees with the proposed plan (n.º 8)
  deriving Repr

inductive ResultadoAF
  | emCurso                  -- the period is running
  | aguardaABE               -- n.º 9
  | decisaoConjunta          -- n.ºs 3, 13 a)
  | conformeABE              -- n.º 9
  | bdpAprovaPlanoGrupo      -- n.º 7
  | bdpDecisaoAutonoma       -- n.º 8
  | aplicaDecisoesAlheias    -- n.ºs 12, 13 b): it may agree with the other non-dissenting authorities, and applies their decisions
  deriving DecidableEq, Repr

/-- Last day for the joint decision: 120 days from the transmission of the information by the
group-level resolution authority.

Source: DL 298/1992 [corpo] art. 138-AF n.º 3, art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966
[anexo] art. 279 b), e) (vigor 1900-01-01). -/
def limiteAF (C : Cal) (p : ProcessoAF) : Nat := ccEnd C p.transmissao.toDays 120

/-- Last day for the decision of the European Banking Authority: 30 days.

Source: DL 298/1992 [corpo] art. 138-AF n.º 10, art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966
[anexo] art. 279 b), e) (vigor 1900-01-01). -/
def limiteABE (C : Cal) (p : ProcessoAF) : Nat := ccEnd C p.inicioPrazoABE.toDays 30

/-- On `hoje`, a request for assistance binds the Banco de Portugal: it was already made, during the
period of n.º 3 («durante o prazo aí estabelecido», which starts with the transmission) and before
the joint decision, and was not validly opposed under n.º 11.

Source: DL 298/1992 [corpo] art. 138-AF n.ºs 9, 11 (vigor 2022-12-10). -/
def pedidoEficazAF (C : Cal) (p : ProcessoAF) (hoje : Date) : Bool :=
  match p.pedidoABE with
  | none => false
  | some pedido =>
      decide (p.transmissao ≤ pedido) && decide (pedido.toDays ≤ limiteAF C p) &&
      decide (pedido ≤ hoje) && !p.oposicaoOrcamental &&
      (match p.decisaoConjunta with | some conjunta => decide (pedido < conjunta) | none => true)

/-- By `hoje` the European Banking Authority has answered the request, within the 30 days. A
decision from before the request is not an answer to it: «aguarda pela decisão».

Source: DL 298/1992 [corpo] art. 138-AF n.ºs 9, 10 (vigor 2022-12-10). -/
def respostaABE (C : Cal) (p : ProcessoAF) (hoje : Date) : Bool :=
  match p.pedidoABE, p.decisaoABE with
  | some pedido, some decisao =>
      decide (pedido ≤ decisao) && decide (decisao.toDays ≤ limiteABE C p) &&
        decide (decisao ≤ hoje)
  | _, _ => false

/-- State of the procedure on `hoje`. A joint decision within the 120 days is applied. If assistance
was duly asked for, the Banco de Portugal waits and follows the decision of the European Banking
Authority. Without a request, or without that decision within 30 days, the procedure goes on until
the 120 days are over («Na falta de uma decisão conjunta nos termos do disposto no n.º 3»); then the
Banco de Portugal approves the group plan itself (group authority) or, as authority of a subsidiary,
takes its own decision if it disagrees and otherwise applies those of the others.

Source: DL 298/1992 [corpo] art. 138-AF n.ºs 3, 7 to 10, 12, 13 (vigor 2022-12-10). -/
def estadoAF (C : Cal) (papel : PapelAF) (p : ProcessoAF) (hoje : Date) : ResultadoAF :=
  let propria : ResultadoAF := match papel with
    | .autoridadeDoGrupo => .bdpAprovaPlanoGrupo
    | .autoridadeDeFilial => if p.bdpDiscorda then .bdpDecisaoAutonoma else .aplicaDecisoesAlheias
  let houveConjunta := match p.decisaoConjunta with
    | some conjunta => decide (conjunta.toDays ≤ limiteAF C p) && decide (conjunta ≤ hoje)
    | none => false
  if houveConjunta then .decisaoConjunta
  else if pedidoEficazAF C p hoje && respostaABE C p hoje then .conformeABE
  else if pedidoEficazAF C p hoje && decide (hoje.toDays ≤ limiteABE C p) then .aguardaABE
  else if hoje.toDays ≤ limiteAF C p then .emCurso
  else propria

/-- Once both the 120 days and the 30 days have passed, there is always a decision to apply: no silence of the other authorities or of the
European Banking Authority blocks the plan. -/
theorem AF_nunca_bloqueia (C : Cal) (papel : PapelAF) (p : ProcessoAF) (hoje : Date)
    (h1 : limiteAF C p < hoje.toDays) (h2 : limiteABE C p < hoje.toDays) :
    estadoAF C papel p hoje ≠ .emCurso ∧ estadoAF C papel p hoje ≠ .aguardaABE := by
  unfold estadoAF
  simp only [Nat.not_le.mpr h1, Nat.not_le.mpr h2, decide_false, Bool.and_false, if_false]
  cases papel <;> (repeat' split) <;> simp_all

/-- While the 120 days run, no decision that needs the lack of a joint one applies. -/
theorem AF_sem_decisao_propria_no_prazo (C : Cal) (papel : PapelAF) (p : ProcessoAF) (hoje : Date)
    (h : hoje.toDays ≤ limiteAF C p) :
    estadoAF C papel p hoje ∈
      [ResultadoAF.emCurso, .aguardaABE, .decisaoConjunta, .conformeABE] := by
  unfold estadoAF
  simp only [h, if_true]
  (repeat' split) <;> simp

/-- Transmission on 1 January 2026, so the 120 days end on 1 May, a holiday, and move to the 2nd.
With a request to the European Banking Authority on 10 January and no answer, the procedure is still
running on 15 February and the own decision applies from 3 May on. A request of 1 March does not
make the Banco de Portugal wait on 1 February. -/
example :
    let processo : Date → ProcessoAF := fun pedido =>
      ⟨⟨2026, 1, 1⟩, none, some pedido, false, pedido, none, false⟩
    estadoAF pt .autoridadeDoGrupo (processo ⟨2026, 1, 10⟩) ⟨2026, 2, 9⟩ = .aguardaABE ∧
    estadoAF pt .autoridadeDoGrupo (processo ⟨2026, 1, 10⟩) ⟨2026, 2, 15⟩ = .emCurso ∧
    estadoAF pt .autoridadeDoGrupo (processo ⟨2026, 1, 10⟩) ⟨2026, 5, 2⟩ = .emCurso ∧
    estadoAF pt .autoridadeDoGrupo (processo ⟨2026, 1, 10⟩) ⟨2026, 5, 3⟩ = .bdpAprovaPlanoGrupo ∧
    estadoAF pt .autoridadeDoGrupo (processo ⟨2026, 3, 1⟩) ⟨2026, 2, 1⟩ = .emCurso := by
  decide +kernel

/-! ## Simplified obligations -/

/-- Source: DL 298/1992 [corpo] art. 138-AI n.º 2 (vigor 2022-12-10). Institutions to which the simplified obligations of n.º 1 cannot apply:
a) significant under article 6 n.º 4 of Regulation 1024/2013; b) total assets above 30 000 000 000 €; c) assets above 20 % of GDP, unless
total assets are below 5 000 000 000 €. Amounts in cents. -/
def excluidaAI (significativa : Bool) (ativo pib : Cents) : Bool :=
  significativa || decide (ativo > 3000000000000) ||
  (decide (ativo * 100 > 20 * pib) && !decide (ativo < 500000000000))

/-- The simplified obligations of 138-AI n.º 1. -/
inductive SimplificacaoAI
  | planoSimplificado | revisaoMenosFrequente | dispensaElementosInformacao | avaliacaoMenosPormenorizada
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AI n.ºs 1, 2, 8 (vigor 2022-12-10). Any simplification a) to d) is allowed if the institution is not
excluded by n.º 2, the Banco de Portugal so decided in view of the potential impact of its insolvency (and the criteria of n.º 3), and the
decision has not been revoked, which it may do at any time. -/
def simplificacaoAI (significativa : Bool) (ativo pib : Cents) (decisao : SimplificacaoAI → Bool) (revogada : Bool)
    (s : SimplificacaoAI) : Bool :=
  !excluidaAI significativa ativo pib && decisao s && !revogada

/-- Source: DL 298/1992 [corpo] art. 138-AI n.º 1 b) (vigor 2022-12-10). Maximum interval between reviews for `deveReverAE` and `deveReverAF`:
12 months, or the longer one fixed under the simplified regime. -/
def intervaloRevisaoAI (revisaoMenosFrequente : Bool) (mesesFixados : Nat) : Nat :=
  if revisaoMenosFrequente then max 12 mesesFixados else 12

/-- Source: DL 298/1992 [corpo] art. 138-AI n.ºs 4, 8 (vigor 2022-12-10). No individual plan is needed for institutions permanently affiliated to a
central body if the Banco de Portugal considers a joint plan sufficient and has not revoked that decision. The exclusions of n.º 2 concern
n.º 1 only. -/
def dispensaPlanoAutonomoAI (associadaOrganismoCentral planoConjuntoSuficiente revogada : Bool) : Bool :=
  associadaOrganismoCentral && planoConjuntoSuficiente && !revogada

/-- Who reports the information of 138-AH. -/
inductive InformanteAI
  | propriaInstituicao | organismoCentral
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-AI n.º 5 (vigor 2022-12-10). In the case of n.º 4 the affiliated institutions may be released from the duty
of 138-AH n.º 1; the central body then reports for them. -/
def informanteAI (planoConjunto dispensaInformacao : Bool) : InformanteAI :=
  if planoConjunto && dispensaInformacao then .organismoCentral else .propriaInstituicao

/-- With a GDP of at least 150 000 000 000 €, alínea c) of 138-AI n.º 2 adds nothing to b): only significance and the 30 000 000 000 € count. -/
theorem c_absorvida (sig : Bool) (a pib : Cents) (h : 15000000000000 ≤ pib) :
    excluidaAI sig a pib = (sig || decide (a > 3000000000000)) := by
  have h' : (15000000000000 : Int) ≤ pib := h
  unfold excluidaAI
  by_cases h1 : a > 3000000000000
  · simp [h1]
  · have : ¬ a * 100 > 20 * pib := by
      have : ¬ (a : Int) > 3000000000000 := h1
      show ¬ (a : Int) * 100 > 20 * pib
      omega!
    simp [h1, this]

/-- With a GDP below 25 000 000 000 €, the 20 % ratio never decides: a non-significant institution is excluded exactly from 5 000 000 000 € of
assets, inclusive. -/
theorem limiar_pib_pequeno (a pib : Cents) (h : pib < 2500000000000) :
    excluidaAI false a pib = true ↔ a ≥ 500000000000 := by
  have h' : (pib : Int) < 2500000000000 := h
  simp only [excluidaAI, Bool.false_or, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
    Bool.not_eq_true', decide_eq_false_iff_not]
  constructor
  · intro x
    rcases x with x | x
    · have : (a : Int) > 3000000000000 := x
      show (a : Int) ≥ 500000000000
      omega!
    · have := x.2
      exact Int.not_lt.mp this
  · intro x
    have x' : (a : Int) ≥ 500000000000 := x
    refine Or.inr ⟨?_, Int.not_lt.mpr x⟩
    show (a : Int) * 100 > 20 * pib
    omega!

end Law.Acts.DL_298_1992.P004
