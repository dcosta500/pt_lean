import Law.Common

/-!
# Portaria n.º 60-C/2015 (anexo, FEEI education and training), batch 001

## Formalized
* anexo art. 3 (n.º 1 to 5): public funding is EU plus national public contribution; the maximum co-financing rate
  of the table, raised up to 100 % when n.º 2 or n.º 3 is authorised; who bears the national contribution (n.º 4, n.º 5).
* anexo art. 8: right to an advance and the 85 % ceiling on advance plus reimbursements (n.º 2).
* anexo art. 9: payment suspension (n.º 1), reversion to the Agência after one year (n.º 2), the 60, 40 and 30
  working-day suspensions with their revocation consequence (n.º 3, 4, 5).
* anexo art. 10-A: start of the operation within 90 working days and caducidade (n.º 1, 2).
* anexo art. 14: which operations are eligible, minors as trainees, the CQ requirement (n.º 2 to 9, 11, 13).
* anexo art. 17 n.º 5 and art. 26 n.º 5: compliance with several targets is the simple average of the levels.
* anexo art. 21 n.º 4 and n.º 5: shares of doctoral and RIS3-aligned advanced training.
* anexo art. 22: one third limit on same-institution hosting, 48 month cap, ineligible recipients.
* anexo art. 25 b) and others: eligible expenses and the 3 % limit on scholarships outside the EU.
* anexo art. 30 n.º 11: 48 month cap.
* anexo art. 41: land purchase limit of 10 %, infrastructure funded less than 10 years ago, "other expenses".
* anexo art. 43: three further grounds for revocation.

## Modelling choices and readings
* The table of art. 3 n.º 1 is "(ver documento original)" in the DB: the table maximum is the parameter `taxaTabela`.
* Working days (dias úteis) are not computed from a calendar: callers pass the number of working days elapsed. Calendar
  days of art. 43 b) are plain `Nat`.
* "Decorrido o prazo de um ano" (art. 9 n.º 2) is read as strictly after the anniversary of the notification.
* Art. 8 n.º 2 "a soma do adiantamento e dos reembolsos pagos não exceda 85 %": read as the sum counting the payment
  being processed (reading B). `art8_n2_leituraA` is the other reading (only what was already paid); they differ.
* Art. 9 n.º 3 and n.º 4 fix a "prazo não superior" to 60/40 working days; the text counts n.º 4 from the notification
  and does not say what n.º 3 counts from. Both are modelled as: elapsed working days at most the fixed term, which is
  at most the legal limit, else a revocation ground. For n.º 5 the limit is 30 working days.
* Art. 22 n.º 4 b) speaks of those who hold a doctorate "à data de ingresso no doutoramento": read as applying to
  doctoral recipients only; a post-doctoral recipient necessarily holds one.
* Art. 41 n.º 2 e): "despesa total elegível" includes the land itself.

## Theorems
* `art8_leituras_diferem`: the two readings of art. 8 n.º 2 differ (exact case).
* `suspensao_nunca_excede_limite`: a suspension under art. 9 never runs beyond the legal limit.
* `media_pode_compensar`: with art. 17 n.º 5 a missed target can be offset by an over-achieved one.
* `taxa_admissivel_le_100`, `teto_ge_tabela`: the art. 3 ceiling never exceeds 100 % nor drops below the table.
* `eef_nivel2_sempre`: the level-2 case of art. 14 n.º 8 b) is already covered by n.º 8 a).
* `art21_n4_iff`: the half rule is exactly doctoral at least post-doctoral.
* `media_limitada`: if every level is at most 100 % the average is at most 100 %.

## Findings
None.

## Left out
* Art. 3 n.º 1 table (data gap); art. 17 n.º 2 list of indicators per programme and n.º 1, 3, 4 (aviso content,
  qualitative); art. 21 n.º 1 to 3 lists of actions; art. 22 n.º 1 a), 2 (qualitative); art. 30 n.º 1 to 10, 12 lists of
  eligible operations; art. 26 n.º 2 to 4; art. 25 c), d) are revoked.
-/

namespace Law.Acts.Portaria_60_C_2015.P001

open Law

/-! ## Art. 3 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Public funding is the EU contribution plus
the national public contribution. -/
def financiamentoPublico (europeia nacional : Cents) : Cents := europeia + nacional

/-- Source: Portaria 60-C/2015 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Ceiling of the co-financing rate (milli-percent):
the table maximum, or up to 100 % when the managing authorities show the axis rate is respected and the CIC authorises. -/
def art3_n2_teto (taxaTabela : Rate) (demonstrouEixo autorizadoCIC : Bool) : Rate :=
  if demonstrouEixo && autorizadoCIC then 100000 else taxaTabela

/-- Source: Portaria 60-C/2015 [anexo] art. 3 n.º 3 (vigor 1900-01-01). The CIC may also authorise maximum rates up to
100 % in exceptional situations arising from EU law (to be regularised in later reprogrammings). -/
def art3_n3_teto (taxaTabela : Rate) (excecaoLegislacaoComunitaria autorizadoCIC : Bool) : Rate :=
  if excecaoLegislacaoComunitaria && autorizadoCIC then 100000 else taxaTabela

/-- Combined ceiling of art. 3 n.º 2 and n.º 3: the larger of the two. -/
def art3_teto (taxaTabela : Rate) (demonstrouEixo excecaoUE autorizadoCIC : Bool) : Rate :=
  max (art3_n2_teto taxaTabela demonstrouEixo autorizadoCIC) (art3_n3_teto taxaTabela excecaoUE autorizadoCIC)

/-- Source: Portaria 60-C/2015 [anexo] art. 3 n.º 2 (vigor 1900-01-01). A proposed rate is admissible if it does not
exceed the ceiling (the encoding of art. 3 n.º 2 and n.º 3 together). -/
def taxaAdmissivel (taxaTabela proposta : Rate) (demonstrouEixo excecaoUE autorizadoCIC : Bool) : Bool :=
  decide (proposta ≤ art3_teto taxaTabela demonstrouEixo excecaoUE autorizadoCIC)

/-- Source: Portaria 60-C/2015 [anexo] art. 3 n.º 4 e n.º 5 (vigor 1900-01-01). A public-sector beneficiary bears
the national public contribution itself (DL 137/2014 art. 67 n.º 3), unless a despacho under n.º 5 sets other conditions. -/
def contribuicaoNacionalSuportadaPeloBeneficiario (beneficiarioSetorPublico despachoCondicoesDiversas : Bool) : Bool :=
  beneficiarioSetorPublico && !despachoCondicoesDiversas

/-- If the table maximum is at most 100 %, no admissible rate exceeds 100 %. -/
theorem taxa_admissivel_le_100 (t p : Int) (a b c : Bool) (ht : t ≤ 100000)
    (h : taxaAdmissivel t p a b c = true) : p ≤ 100000 := by
  cases a <;> cases b <;> cases c <;>
    simp [taxaAdmissivel, art3_teto, art3_n2_teto, art3_n3_teto, Int.max_def] at h <;>
    (try split at h) <;> (try dsimp only [Rate] at h) <;> omega

/-- The ceiling never lowers the table maximum. -/
theorem teto_ge_tabela (t : Int) (a b c : Bool) (ht : t ≤ 100000) : t ≤ art3_teto t a b c := by
  cases a <;> cases b <;> cases c <;>
    simp [art3_teto, art3_n2_teto, art3_n3_teto, Int.max_def] <;> omega

/-! ## Art. 8 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Acceptance of the approval decision gives the
right to an advance as soon as the operation starts. -/
def art8_n1_direitoAdiantamento (decisaoAceite operacaoIniciada : Bool) : Bool :=
  decisaoAceite && operacaoIniciada

/-- Source: Portaria 60-C/2015 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Reimbursement requests are monthly or less
frequent: the interval between requests is at least one month. -/
def art8_n2_periodicidade (intervaloMeses : Nat) : Bool := decide (1 ≤ intervaloMeses)

/-- Source: Portaria 60-C/2015 [anexo] art. 8 n.º 2 (vigor 1900-01-01). A reimbursement is paid only if advance plus
reimbursements paid, including this one, do not exceed 85 % of the total approved amount (reading B). -/
def art8_n2_pagavel (adiantamento reembolsosPagos pedido totalAprovado : Cents) : Bool :=
  decide (100 * (adiantamento + reembolsosPagos + pedido) ≤ 85 * totalAprovado)

/-- Other reading of art. 8 n.º 2: only what was already paid counts (reading A). -/
def art8_n2_leituraA (adiantamento reembolsosPagos totalAprovado : Cents) : Bool :=
  decide (100 * (adiantamento + reembolsosPagos) ≤ 85 * totalAprovado)

/-- The two readings differ: with 85 % already paid, reading A still pays a further request, reading B does not. -/
theorem art8_leituras_diferem :
    art8_n2_leituraA 20000 65000 100000 = true ∧ art8_n2_pagavel 20000 65000 1 100000 = false := by decide

/-- Under reading B the total paid never exceeds 85 % of the approved amount. -/
theorem art8_pagavel_limite (a r p t : Cents) (h : art8_n2_pagavel a r p t = true) :
    100 * (a + r + p) ≤ 85 * t := by
  simpa [art8_n2_pagavel] using h

/-! ## Art. 9 -/

/-- Outcome of a suspension rule: no suspension, suspended, or a ground for revocation of the support. -/
inductive Efeito where
  | semSuspensao
  | suspenso
  | fundamentoRevogacao
  deriving DecidableEq, Repr

/-- Current unregularised situations listed in art. 9 n.º 1. -/
structure Situacao1 where
  fiscoNaoRegularizado : Bool
  segurancaSocialNaoRegularizada : Bool
  feeiNaoRegularizado : Bool
  contaBancariaMudadaSemComunicacao : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 60-C/2015 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Payments are suspended while any of the
situations is present (it lasts until regularisation, so the fields describe the current state). -/
def art9_n1_suspensao (s : Situacao1) : Bool :=
  s.fiscoNaoRegularizado || s.segurancaSocialNaoRegularizada || s.feeiNaoRegularizado
    || s.contaBancariaMudadaSemComunicacao

/-- Source: Portaria 60-C/2015 [anexo] art. 9 n.º 2 (vigor 1900-01-01). After one year from the notification of the
suspension (and while it persists) the payments owed revert to the Agência. -/
def art9_n2_reverte (notificacao hoje : Date) (suspensaoPersiste : Bool) : Bool :=
  suspensaoPersiste && decide (notificacao.key + 10000 < hoje.key)

/-- Source: Portaria 60-C/2015 [anexo] art. 9 n.º 2 (vigor 1900-01-01). The support of the application is reduced by
the amount reverted. -/
def art9_n2_apoioReduzido (apoio valorRevertido : Cents) : Cents := apoio - valorRevertido

/-- Shared shape of art. 9 n.º 3, 4 and 5: while the trigger holds, payments are suspended for at most `limite`
working days (and at most the fixed term `prazoFixado`); if the beneficiary has not complied by then, there is a
ground for revocation. -/
def suspensaoComPrazo (limite prazoFixado diasUteisDecorridos : Nat) (gatilho cumprido : Bool) : Efeito :=
  if !gatilho || cumprido then Efeito.semSuspensao
  else if diasUteisDecorridos ≤ min prazoFixado limite then Efeito.suspenso
  else Efeito.fundamentoRevogacao

/-- Source: Portaria 60-C/2015 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Art. 14 n.º 2 DL 159/2014 situation or
indication of criminal wrongdoing: suspension until a suitable guarantee is given, within at most 60 working days, else
art. 23 n.º 3 i) DL 159/2014 applies. -/
def art9_n3 (prazoFixado diasUteisDecorridos : Nat) (gatilho garantiaPrestada : Bool) : Efeito :=
  suspensaoComPrazo 60 prazoFixado diasUteisDecorridos gatilho garantiaPrestada

/-- Source: Portaria 60-C/2015 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Deficient process organisation: suspension
for at most 40 working days from the notification; not sending the requested documents then revokes (art. 23 n.º 3 g)). -/
def art9_n4 (prazoFixado diasUteisDesdeNotificacao : Nat) (deficiencias elementosEnviados : Bool) : Efeito :=
  suspensaoComPrazo 40 prazoFixado diasUteisDesdeNotificacao deficiencias elementosEnviados

/-- Source: Portaria 60-C/2015 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Debts to trainees under ESF funding:
suspension until regularised, at most 30 working days, else revocation. -/
def art9_n5 (diasUteisDecorridos : Nat) (dividasAFormandos regularizado : Bool) : Efeito :=
  suspensaoComPrazo 30 30 diasUteisDecorridos dividasAFormandos regularizado

/-- A suspension under art. 9 n.º 3 to 5 never runs beyond the legal limit. -/
theorem suspensao_nunca_excede_limite (limite prazo d : Nat) (g c : Bool)
    (h : suspensaoComPrazo limite prazo d g c = Efeito.suspenso) : d ≤ limite := by
  unfold suspensaoComPrazo at h
  split at h
  · contradiction
  · split at h
    · rename_i h2; exact Nat.le_trans h2 (Nat.min_le_right _ _)
    · contradiction

/-! ## Art. 10-A -/

/-- Source: Portaria 60-C/2015 [anexo] art. 10-A n.º 1 (vigor 1900-01-01). The 90 working days run from the planned
start date or from the date the approval decision became known, whichever is later. -/
def art10A_referencia (dataPrevista dataConhecimentoDecisao : Date) : Date :=
  if dataPrevista.key < dataConhecimentoDecisao.key then dataConhecimentoDecisao else dataPrevista

/-- Source: Portaria 60-C/2015 [anexo] art. 10-A n.º 1 (vigor 1900-01-01). Maximum working days to start the
operation: 90, unless the call for applications fixes another term. -/
def art10A_prazo (prazoAviso : Option Nat) : Nat := prazoAviso.getD 90

/-- Source: Portaria 60-C/2015 [anexo] art. 10-A n.º 2 (vigor 1900-01-01). The approval lapses if the term is
exceeded (`diasUteisAteInicio` is the working days from the reference date to the start, or to now if not started),
unless there is a justified reason not attributable to the beneficiary and accepted by the managing authority. -/
def art10A_caducidade (prazoAviso : Option Nat) (diasUteisAteInicio : Nat)
    (motivoJustificado naoImputavel aceiteAG : Bool) : Bool :=
  decide (art10A_prazo prazoAviso < diasUteisAteInicio) && !(motivoJustificado && naoImputavel && aceiteAG)

/-! ## Art. 14 -/

/-- An operation (type of course) under anexo art. 14 n.º 2 to 11, with the data the statute conditions on. -/
inductive Operacao where
  /-- n.º 2: specialised artistic education, QNQ level. -/
  | artistico (nivelQNQ : Nat)
  /-- n.º 3: education and training of young people, QNQ level and typology T1, T2, ... -/
  | efj (nivelQNQ tipologia : Nat)
  /-- n.º 4 a): vocational courses of the 2nd or 3rd cycle of basic education. -/
  | vocacionalCiclo (ciclo : Nat)
  /-- n.º 4 b): vocational courses of a QNQ level. -/
  | vocacionalNivel (nivelQNQ : Nat)
  /-- n.º 5 a): professional courses of a QNQ level. -/
  | profissional (nivelQNQ : Nat)
  /-- n.º 5 b): three-year arts courses approved by the Ministry, with the listed features. -/
  | profissionalArtes (aprovadoMEC : Bool) (duracaoAnos : Nat) (diplomaBasico certProfNivel2 jovens2Ciclo : Bool)
  /-- n.º 5 c): secondary courses under the private and cooperative education statute. -/
  | profissionalEnsinoParticular (planoProprio : Bool)
  /-- n.º 5 d): professional courses of the Turismo de Portugal hotel and tourism schools. -/
  | profissionalTurismo (escolaTurismoPortugal : Bool)
  /-- n.º 6: apprenticeship courses of a QNQ level. -/
  | aprendizagem (nivelQNQ : Nat)
  /-- n.º 8: adult education and training; `certEscolar` for the school certification, `rvccParcial` for completing
  partial certifications obtained through RVCC. -/
  | eefAdultos (nivelQNQ : Nat) (certEscolar rvccParcial : Bool)
  /-- n.º 11: technological specialisation courses of a QNQ level. -/
  | cet (nivelQNQ : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 60-C/2015 [anexo] art. 14 n.º 2 a 6, 8 e 11 (vigor 1900-01-01). Whether the operation is one
of the eligible operations listed in the article. -/
def art14_operacaoElegivel : Operacao → Bool
  | .artistico n => n == 2 || n == 3 || n == 4
  | .efj n t => n == 2 && (t == 2 || t == 3)
  | .vocacionalCiclo c => c == 2 || c == 3
  | .vocacionalNivel n => n == 4
  | .profissional n => n == 4
  | .profissionalArtes mec anos dip cert jov => mec && anos == 3 && dip && cert && jov
  | .profissionalEnsinoParticular plano => plano
  | .profissionalTurismo escola => escola
  | .aprendizagem n => n == 4
  | .eefAdultos n certEscolar rvccParcial =>
      n == 2 || n == 4 || ((n == 2 && certEscolar || n == 3) && rvccParcial)
  | .cet n => n == 5

/-- Level 2 adult courses are eligible under n.º 8 a) whatever b) says: the level-2 case of b) is redundant. -/
theorem eef_nivel2_sempre (c r : Bool) : art14_operacaoElegivel (.eefAdultos 2 c r) = true := by
  simp [art14_operacaoElegivel]

/-- Source: Portaria 60-C/2015 [anexo] art. 14 n.º 9 (vigor 1900-01-01). The offer of adult courses of n.º 8 b)
(partial RVCC certifications) requires the need to be identified and justified by the Centros Qualifica. -/
def art14_n9_ofertaConstituivel (rvccParcial necessidadeFundamentadaCQ : Bool) : Bool :=
  !rvccParcial || necessidadeFundamentadaCQ

/-- Source: Portaria 60-C/2015 [anexo] art. 14 n.º 7 (vigor 1900-01-01). For the apprenticeship courses of n.º 6,
trainees must be of age or, exceptionally, minors authorised by the IEFP. -/
def art14_n7_formandoElegivel (maiorIdade excecionalMenorAutorizadoIEFP : Bool) : Bool :=
  maiorIdade || excecionalMenorAutorizadoIEFP

/-- Source: Portaria 60-C/2015 [anexo] art. 14 n.º 13 (vigor 1900-01-01). The call for applications may add
conditions narrowing access; an operation is open to application only if it is eligible and meets them. -/
def art14_n13_acessivel (elegivel cumpreCondicoesAviso : Bool) : Bool := elegivel && cumpreCondicoesAviso

/-! ## Art. 17 n.º 5 and art. 26 n.º 5 -/

/-- Level of compliance (milli-percent, rounded down) of one contracted target; `objetivo` must be positive. -/
def nivelCumprimento (alcancado objetivo : Nat) : Nat := alcancado * 100000 / objetivo

/-- Source: Portaria 60-C/2015 [anexo] art. 17 n.º 5 (vigor 1900-01-01). With more than one contracted target, the
degree of compliance of the operation is the simple average of the levels of compliance (milli-percent, rounded down). -/
def art17_n5_cumprimento (niveis : List Nat) : Nat := niveis.sum / niveis.length

/-- Source: Portaria 60-C/2015 [anexo] art. 26 n.º 5 (vigor 1900-01-01). Same rule as art. 17 n.º 5 for the
operations of Title II. -/
def art26_n5_cumprimento (niveis : List Nat) : Nat := art17_n5_cumprimento niveis

/-- A missed target (0 %) can be offset by an over-achieved one (200 %): the average is 100 %. -/
theorem media_pode_compensar : art17_n5_cumprimento [0, 200000] = 100000 := by decide

private theorem sum_le_mul (c : Nat) : ∀ l : List Nat, (∀ x ∈ l, x ≤ c) → l.sum ≤ l.length * c
  | [], _ => by simp
  | x :: xs, h => by
    have h1 := h x (by simp)
    have h2 := sum_le_mul c xs (fun y hy => h y (by simp [hy]))
    simp only [List.sum_cons, List.length_cons]
    rw [Nat.succ_mul]; omega

/-- If every level of compliance is at most 100 %, so is the average. -/
theorem media_limitada (niveis : List Nat) (h : ∀ x ∈ niveis, x ≤ 100000) :
    art17_n5_cumprimento niveis ≤ 100000 := by
  unfold art17_n5_cumprimento
  rcases Nat.eq_zero_or_pos niveis.length with h0 | hpos
  · simp [h0]
  · exact (Nat.div_le_iff_le_mul_add_pred hpos).2
      (by have := sum_le_mul 100000 niveis h; rw [Nat.mul_comm]; omega)

/-! ## Art. 21 -/

/-- Advanced training financed, in cents. -/
structure FormacaoAvancada where
  doutoral : Cents
  posDoutoral : Cents
  deriving DecidableEq, Repr

/-- Source: Portaria 60-C/2015 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Doctoral programmes are at least half of the
advanced training financed (doctoral plus post-doctoral). -/
def art21_n4 (f : FormacaoAvancada) : Bool :=
  decide (f.doutoral + f.posDoutoral ≤ 2 * f.doutoral)

/-- Source: Portaria 60-C/2015 [anexo] art. 21 n.º 5 (vigor 1900-01-01). At least two thirds of the doctoral and
post-doctoral amount is aligned with the national and regional RIS3 strategies or other national priorities. -/
def art21_n5 (f : FormacaoAvancada) (alinhado : Cents) : Bool :=
  decide (2 * (f.doutoral + f.posDoutoral) ≤ 3 * alinhado)

/-- With non-negative amounts the half rule is exactly: doctoral is at least post-doctoral. -/
theorem art21_n4_iff (f : FormacaoAvancada) : art21_n4 f = true ↔ f.posDoutoral ≤ f.doutoral := by
  obtain ⟨x, y⟩ := f
  simp only [art21_n4, decide_eq_true_eq]
  show x + y ≤ 2 * x ↔ y ≤ x
  dsimp only [Cents] at x y ⊢
  omega

/-! ## Art. 22 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 22 n.º 1 c) (vigor 1900-01-01). The operation may not include more than one
third of doctoral and post-doctoral recipients hosted by the institution they attended before or where they work. -/
def art22_n1_c (mesmaInstituicao totalDestinatarios : Nat) : Bool :=
  decide (3 * mesmaInstituicao ≤ totalDestinatarios)

/-- Source: Portaria 60-C/2015 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Maximum duration of the operations of
art. 21 n.º 2 c) is 48 months. -/
def art22_n3_duracaoValida (meses : Nat) : Bool := decide (meses ≤ 48)

/-- Kind of recipient of art. 22. -/
inductive Destinatario where
  | doutoramento
  | posDoutoramento
  deriving DecidableEq, Repr

/-- Source: Portaria 60-C/2015 [anexo] art. 22 n.º 4 (vigor 1900-01-01). A recipient is ineligible if already
co-financed by non-repayable grants for the same purpose, or (doctoral recipient) if already a doctor on enrolment. -/
def art22_n4_elegivel (d : Destinatario) (jaCofinanciadoMesmoFim jaDoutorNoIngresso : Bool) : Bool :=
  !jaCofinanciadoMesmoFim && !(d == Destinatario.doutoramento && jaDoutorNoIngresso)

/-! ## Art. 25 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 25 b) (vigor 1900-01-01). Scholarships under art. 21 n.º 2 c) held outside
the EU are limited to 3 % of the ESF budget of each regional operational programme (continent). -/
def art25_b_limiteForaUE (bolsasForaUE orcamentoFSE : Cents) : Bool :=
  decide (100 * bolsasForaUE ≤ 3 * orcamentoFSE)

/-- Eligible expense categories of art. 25 (in actions running on real costs). -/
inductive Despesa25 where
  | bolsaMobilidade                -- a)
  | bolsaDoutoramento (foraUE : Bool) -- b)
  | gestaoLinhasCredito            -- e)
  | categoriaAcaoF (acaoF : Bool)  -- f) i) to ix), only within the action of art. 21 n.º 1 f)
  deriving DecidableEq, Repr

/-- Source: Portaria 60-C/2015 [anexo] art. 25 (vigor 1900-01-01). An expense is eligible only in actions running on
real costs and if it is one of the listed kinds; scholarships abroad also need the 3 % limit to be respected. -/
def art25_despesaElegivel (custosReais : Bool) (d : Despesa25) (limiteForaUERespeitado : Bool) : Bool :=
  custosReais &&
    match d with
    | .bolsaMobilidade => true
    | .bolsaDoutoramento foraUE => !foraUE || limiteForaUERespeitado
    | .gestaoLinhasCredito => true
    | .categoriaAcaoF acaoF => acaoF

/-! ## Art. 30 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 30 n.º 11 (vigor 1900-01-01). Maximum duration of the operations of
art. 30 n.º 1 d) is 48 months. -/
def art30_n11_duracaoValida (meses : Nat) : Bool := decide (meses ≤ 48)

/-! ## Art. 41 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 41 n.º 2 e) (vigor 1900-01-01). Land purchase is eligible if
indispensable, legal conditions are met, and it does not exceed 10 % of the total eligible expense. -/
def art41_n2_e_terrenos (imprescindivel condicoesLegais : Bool) (terrenos despesaTotalElegivel : Cents) : Bool :=
  imprescindivel && condicoesLegais && decide (10 * terrenos ≤ despesaTotalElegivel)

/-- Source: Portaria 60-C/2015 [anexo] art. 41 n.º 2 h) (vigor 1900-01-01). Other expenses necessary to the operation
are eligible if they fit the typology and limits of the applicable rules, are justified and itemised by the beneficiary
and approved by the managing authority. -/
def art41_n2_h_outras (enquadra fundamentadaEDiscriminada aprovadaAG : Bool) : Bool :=
  enquadra && fundamentadaEDiscriminada && aprovadaAG

/-- Source: Portaria 60-C/2015 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Modernisation of infrastructure financed less
than 10 years ago is not eligible. -/
def art41_n3_modernizacaoElegivel (financiamentoAnterior intervencao : Date) : Bool :=
  decide (financiamentoAnterior.key + 100000 ≤ intervencao.key)

/-! ## Art. 43 -/

/-- Source: Portaria 60-C/2015 [anexo] art. 43 a) (vigor 1900-01-01). Failing to keep the required accounting record
of expenses, revenues and support received is a ground for revocation. -/
def art43_a (registoContabilisticoCumprido : Bool) : Bool := !registoContabilisticoCumprido

/-- Source: Portaria 60-C/2015 [anexo] art. 43 b) (vigor 1900-01-01). Not starting execution within 180 days of signing
the acceptance term is a ground for revocation, unless justified by the beneficiary and accepted by the managing
authority (`diasAteInicio` counts calendar days from signing to the start, or to now if not started). -/
def art43_b (diasAteInicio : Nat) (motivoApresentado aceiteAG : Bool) : Bool :=
  decide (180 < diasAteInicio) && !(motivoApresentado && aceiteAG)

/-- Source: Portaria 60-C/2015 [anexo] art. 43 c) (vigor 1900-01-01). Using the co-funded assets for another purpose,
leasing, alienating or encumbering them is a ground for revocation, unless duly justified and authorised. -/
def art43_c (desvioOuOnus fundamentadoEAutorizado : Bool) : Bool := desvioOuOnus && !fundamentadoEAutorizado

end Law.Acts.Portaria_60_C_2015.P001
