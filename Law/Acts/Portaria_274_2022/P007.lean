import Law.Common

/-!
# Portaria 274/2022 (Regulamento de Uniformes da AT), part 7

## Articles formalized
Decreto: 3 (entry into force six months after publication; six-month transition after which non-regulation
articles are banned; the director-general may alter the transition).
Anexo: 3 (situations where wearing the uniform is forbidden, with the two authorisation exceptions of a) and g)),
5 (male ceremonial uniform: closed list of pieces, fabric composition, black socks only), 6 (female ceremonial
uniform: closed list, prenatal pieces, beige collants only), 7 (operational uniform pieces; criminal-investigation-only
pieces; female uniform gets the same pieces), 8 (protective equipment that may be supplied when functions require it),
11 (stars on the insignia of managers by grade), 17 (allocation of the uniform, +50 % duration for non-permanent use,
reduction up to 50 % by despacho, renewal cost borne by the worker unless the exception applies, duty to report).
Triaged: none.

## Modelling choices and readings
* Decreto art. 3: publication date 2022-11-11 (Diário da República n.º 218/2022, as shown in the DB header).
  A period of months ends on the same day number of the target month (clamped to the month length);
  `addMonths` is defined locally. "a contar daquela data" (n.º 2) is read as the entry-into-force date of n.º 1;
  the alternative (publication date) makes the transition end on the very day the Portaria enters into force
  (`transicao_leitura_publicacao_vazia`). The n.º 3 despacho is an optional override of the end date.
* Anexo art. 3: each situation is a `Bool` input; "autorizadas no quadro da legislação em vigor" (a) and
  "superiormente autorizado" (g) are `Bool` inputs. Only those two situations can be lifted by authorisation
  (`autorizacao_so_levanta_a_g`).
* Anexo arts. 5-8: pieces are enumerations; the lists are closed ("é constituído pelas seguintes peças", and anexo
  art. 2 n.º 8 bans unlisted pieces — not in this batch, so not relied on in code). Fabric descriptions are kept
  only where they carry numbers that can be checked (54 % + 44 % + 2 % = 100 %).
  Art. 6 n.º 2: prenatal pieces need pregnancy and "quando necessário" (a `Bool` input).
  Art. 7 n.º 3: the female operational uniform has the same pieces "com as devidas adaptações" (modelled as same set).
  Art. 8: supply is discretionary ("poderão") and conditioned on "sempre que o exercício das funções o exijam"
  (a `Bool` input); the model gives when supply is *permitted*, never a duty.
* Anexo art. 17: durations come from anexo III (not in this batch, not in the text): the map duration is a parameter
  `base` (any time unit). Durations are returned doubled (`twice`) to keep the +50 % exact.
  n.º 5 reduction is read as choosing a value `r` with `base/2 ≤ r ≤ base` (i.e. `2r ≥ base`), under exceptional
  justification and despacho. n.º 4 and n.º 5 are read as composable; the lawful range is `[base/2, 3·base/2]`
  (`duracao_limites`).
* Anexo art. 17 n.º 7: «exceto se tal resultar de situação de caso fortuito ou de força maior ou acidente, ocorrido
  no exercício das funções ou por causa destas» — whether "ocorrido no exercício" qualifies only the accident or
  also the fortuitous / force-majeure event is unclear; both readings are given and differ exactly for a fortuitous
  event outside service (`renovacao_leituras_diferem`). Confirmation by the superior is required in both.

## Notes (not findings)
* Anexo art. 17 n.º 4 refers to «mapa referido no número anterior», but the map is cited in n.º 1, not n.º 3
  (which cites art. 2). The target is unambiguous (the only map is anexo III); no rule changes.
* Decreto art. 3 n.º 2 ambiguity above: under the natural reading the transition ends 2023-11-11.

## Findings
None.

## Left out
Physical specifications of the pieces (cut, buttons, colours, figures 1-44), anexo III durations, distribution
procedure details left to despacho.
-/

namespace Law.Acts.Portaria_274_2022.P007

open Law

/-! ## Decreto art. 3 — entry into force and transition -/

/-- Add `k` months, keeping the day number and clamping it to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 274/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Publication date of the Portaria (DR n.º 218/2022, 2022-11-11). -/
def publicacao : Date := ⟨2022, 11, 11⟩

/-- Source: Portaria 274/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Enters into force six months after publication. -/
def entradaEmVigor : Date := addMonths publicacao 6

/-- Source: Portaria 274/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). End of the six-month transition counted from a start date. -/
def fimTransicaoDesde (inicio : Date) : Date := addMonths inicio 6

/-- Source: Portaria 274/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). End of the transition, read as counted from entry into force; n.º 3: a despacho of the director-general may set another end date. -/
def fimTransicao (despacho : Option Date) : Date :=
  match despacho with
  | some d => d
  | none => fimTransicaoDesde entradaEmVigor

/-- Source: Portaria 274/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Wearing an article not provided for in the Regulamento is forbidden once the transition has ended. -/
def artigoNaoPrevistoProibido (despacho : Option Date) (hoje : Date) : Bool :=
  decide (fimTransicao despacho < hoje)

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2023, 5, 11⟩ := by decide

theorem fimTransicao_sem_despacho : fimTransicao none = ⟨2023, 11, 11⟩ := by decide

/-- Reading "daquela data" as the publication date makes the transition end on the day of entry into force:
n.º 2 would then grant no transition at all. -/
theorem transicao_leitura_publicacao_vazia : fimTransicaoDesde publicacao = entradaEmVigor := by decide

/-- On the snapshot date (no despacho) non-regulation articles are forbidden. -/
theorem proibido_no_snapshot : artigoNaoPrevistoProibido none snapshot = true := by decide

/-! ## Anexo art. 3 — interdiction of the uniform -/

/-- The situations of anexo art. 3 a)-h). -/
structure Situacao where
  manifestacaoOuReuniaoNaoServico : Bool   -- a)
  reuniaoInstalacoesATAutorizada : Bool     -- a) exception
  suspensaoDisciplinarOuPenal : Bool        -- b)
  inatividadePenaDisciplinar : Bool         -- c)
  prisao : Bool                             -- d)
  incapazDesligadoAposentado : Bool         -- e)
  feriasOuLicencaSemRemuneracao : Bool      -- f)
  foraLocalAlemTrajeto : Bool               -- g)
  superiormenteAutorizado : Bool            -- g) exception
  mobilidadeOuCedencia : Bool               -- h)
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2022 [anexo] art. 3 (vigor 1900-01-01). Wearing the uniform (or any piece) is forbidden in situations a)-h), with the exceptions of a) (authorised meetings at AT premises) and g) (superior authorisation). -/
def usoProibido (s : Situacao) : Bool :=
  (s.manifestacaoOuReuniaoNaoServico && !s.reuniaoInstalacoesATAutorizada)
  || s.suspensaoDisciplinarOuPenal
  || s.inatividadePenaDisciplinar
  || s.prisao
  || s.incapazDesligadoAposentado
  || s.feriasOuLicencaSemRemuneracao
  || (s.foraLocalAlemTrajeto && !s.superiormenteAutorizado)
  || s.mobilidadeOuCedencia

/-- Authorisations lift the ban only for a) and g): if any of b)-f), h) holds, the ban stands whatever
authorisations are given. -/
theorem autorizacao_so_levanta_a_g (s : Situacao)
    (h : s.suspensaoDisciplinarOuPenal || s.inatividadePenaDisciplinar || s.prisao
      || s.incapazDesligadoAposentado || s.feriasOuLicencaSemRemuneracao || s.mobilidadeOuCedencia) :
    usoProibido s = true := by
  cases s; revert h; simp only [usoProibido]; decide +revert

/-! ## Anexo arts. 5 and 6 — ceremonial uniforms -/

inductive PecaCerimoniaM
  | casaco | calcas | camisa | gravata | gabardine | cinto | bone | sapatos
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2022 [anexo] art. 5 n.º 1 (vigor 2024-12-24). Closed list of the pieces of the male ceremonial uniform, a)-h). -/
def pecasCerimoniaM : List PecaCerimoniaM :=
  [.casaco, .calcas, .camisa, .gravata, .gabardine, .cinto, .bone, .sapatos]

/-- Fabric composition in milli-percent (polyester, wool, elastane). -/
structure Composicao where
  poliester : Rate
  la : Rate
  elastano : Rate

/-- Source: Portaria 274/2022 [anexo] art. 5 n.º 1 a) (vigor 2024-12-24). Jacket fabric: about 178 g/m2, 54 % polyester, 44 % wool, 2 % elastane (also used by art. 6 n.º 1 a) and n.º 2 c)). -/
def tecidoCasaco : Composicao := ⟨54000, 44000, 2000⟩

/-- Source: Portaria 274/2022 [anexo] art. 5 n.º 1 a) (vigor 2024-12-24). Grammage of the jacket fabric (approximate), g/m2. -/
def gramagemCasaco : Nat := 178

theorem tecidoCasaco_soma_100 :
    tecidoCasaco.poliester + tecidoCasaco.la + tecidoCasaco.elastano = 100000 := by decide

/-- Sock description. -/
structure Peugas where
  preta : Bool
  lisa : Bool
  semEnfeites : Bool

/-- Source: Portaria 274/2022 [anexo] art. 5 n.º 2 (vigor 2024-12-24). Only black, plain, unadorned socks may be worn with the male uniform. -/
def peugasPermitidas (p : Peugas) : Bool := p.preta && p.lisa && p.semEnfeites

inductive PecaCerimoniaF
  | casaco | saia | calcas | camisa | lenco | gravata | gabardine | cinto | chapeu | sapatos
  | tunicaPreNatal | calcasPreNatal | vestidoPreNatal
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2022 [anexo] art. 6 n.º 2 (vigor 2024-12-24). The prenatal pieces a)-c). -/
def PecaCerimoniaF.preNatal : PecaCerimoniaF → Bool
  | .tunicaPreNatal | .calcasPreNatal | .vestidoPreNatal => true
  | _ => false

/-- Source: Portaria 274/2022 [anexo] art. 6 n.º 1 (vigor 2024-12-24). Pieces of the female ceremonial uniform a)-j); n.º 2: the prenatal pieces only during the prenatal period and when necessary. -/
def pecaFPermitida (gravida necessario : Bool) (p : PecaCerimoniaF) : Bool :=
  if p.preNatal then gravida && necessario else true

/-- Source: Portaria 274/2022 [anexo] art. 6 n.º 1 (vigor 2024-12-24). Number of regular pieces a)-j). -/
def pecasCerimoniaF : List PecaCerimoniaF :=
  [.casaco, .saia, .calcas, .camisa, .lenco, .gravata, .gabardine, .cinto, .chapeu, .sapatos]

/-- Source: Portaria 274/2022 [anexo] art. 6 n.º 1 e) (vigor 2024-12-24). Square scarf side, in cm (0,90 m × 0,90 m). -/
def ladoLencoCm : Nat := 90

/-- Collants description. -/
structure Collants where
  lisos : Bool
  bege : Bool
  feitioCorrente : Bool
  semEnfeites : Bool

/-- Source: Portaria 274/2022 [anexo] art. 6 n.º 3 (vigor 2024-12-24). Only plain, beige, standard, unadorned collants may be worn with the female uniform. -/
def collantsPermitidos (c : Collants) : Bool := c.lisos && c.bege && c.feitioCorrente && c.semEnfeites

/-- Prenatal pieces are never available outside pregnancy; regular pieces always are. -/
theorem preNatal_so_gravida (n : Bool) (p : PecaCerimoniaF) :
    pecaFPermitida false n p = !p.preNatal := by
  cases p <;> rfl

/-! ## Anexo art. 7 — operational uniform -/

inductive PecaOperacional
  | parka | calcasMultibolsos | calcoes | poloMangaComprida | poloMangaCurta | camisaMangaComprida
  | camisaMangaCurta | camisola | blusao | barrete | gorro | botas | tenis | cinturao | gravataSeguranca
  | coleteIdentificacao | blusaoDuploUso
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2022 [anexo] art. 7 n.º 2 (vigor 2024-12-24). Pieces created specifically for criminal investigation activities. -/
def PecaOperacional.soInvestigacao : PecaOperacional → Bool
  | .coleteIdentificacao | .blusaoDuploUso => true
  | _ => false

/-- Source: Portaria 274/2022 [anexo] art. 7 n.º 1 (vigor 2024-12-24). A piece belongs to the operational uniform for predominantly operational functions (n.º 1 a)-o)), or, for the n.º 2 pieces, for criminal investigation; n.º 3: the female uniform has the same pieces. -/
def pecaOperacionalAplicavel (operacional investigacaoCriminal : Bool) (p : PecaOperacional) : Bool :=
  if p.soInvestigacao then investigacaoCriminal else operacional

/-- Source: Portaria 274/2022 [anexo] art. 7 n.º 1 n) (vigor 2024-12-24). Belt width in mm (0,06 m); the ceremonial belt of art. 5 n.º 1 f) is 0,03 m. -/
def larguraCinturaoMm : Nat := 60

/-- Source: Portaria 274/2022 [anexo] art. 5 n.º 1 f) (vigor 2024-12-24). Ceremonial belt width in mm (0,03 m). -/
def larguraCintoCerimoniaMm : Nat := 30

/-- Source: Portaria 274/2022 [anexo] art. 7 n.º 1 f) (vigor 2024-12-24). EU / PT flag emblems on the sleeve: 4 cm × 3 cm. -/
def emblemaBandeirasCm : Nat × Nat := (4, 3)

/-- Investigation pieces are not available to an operational worker outside criminal investigation. -/
theorem investigacao_exclusiva (p : PecaOperacional) (h : p.soInvestigacao = true) :
    pecaOperacionalAplicavel true false p = false := by
  simp [pecaOperacionalAplicavel, h]

/-! ## Anexo art. 8 — protective equipment -/

inductive EquipamentoProtecao
  | fatoMacaco | coleteAltaVisibilidade | casacoSoftshell | calcasAltaVisibilidade | parkaBicolor
  | calcasImpermeaveis | botasAgua | botasProtecao | capacete
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2022 [anexo] art. 8 (vigor 2024-12-24). The service may supply items a)-i) whenever the exercise of functions requires it (discretionary: permission, not duty); a protective helmet in common use comes with disposable caps. -/
def fornecimentoPermitido (funcoesExigem : Bool) (_e : EquipamentoProtecao) : Bool := funcoesExigem

/-- Source: Portaria 274/2022 [anexo] art. 8 i) (vigor 2024-12-24). Disposable caps must be supplied with a helmet in common use. -/
def toucasDescartaveisDevidas (e : EquipamentoProtecao) (utilizacaoComum : Bool) : Bool :=
  e == .capacete && utilizacaoComum

/-! ## Anexo art. 11 — insignia of managers -/

inductive CargoDirigente
  | superior1 | superior2 | intermedio1 | intermedio2
  deriving DecidableEq, Repr

/-- Source: Portaria 274/2022 [anexo] art. 11 (vigor 1900-01-01). Number of five-pointed silver stars on gold for each management grade (4, 3, 2, 1). -/
def estrelas : CargoDirigente → Nat
  | .superior1 => 4
  | .superior2 => 3
  | .intermedio1 => 2
  | .intermedio2 => 1

/-- The star count identifies the grade (injective), and every grade has at least one star. -/
theorem estrelas_injetiva (a b : CargoDirigente) (h : estrelas a = estrelas b) : a = b := by
  cases a <;> cases b <;> simp_all [estrelas]

/-! ## Anexo art. 17 — distribution, duration and renewal -/

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Twice the duration of a piece: the anexo III duration `base`, extended by 50 % where the uniform is not used permanently. -/
def duracaoDobro (base : Nat) (usoPermanente : Bool) : Nat :=
  if usoPermanente then 2 * base else 3 * base

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 5 (vigor 1900-01-01). A reduced duration `r` of a map period `base` is lawful in exceptional, justified cases, by despacho of the director-general, down to 50 % (`2r ≥ base`, `r ≤ base`). -/
def reducaoValida (base r : Nat) (excecionalJustificado despachoDG : Bool) : Bool :=
  excecionalJustificado && despachoDG && decide (base ≤ 2 * r) && decide (r ≤ base)

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Twice the lawful duration, with an optional n.º 5 reduced map period `r` (used only if lawful) and the n.º 4 extension applied to it. -/
def duracaoFinalDobro (base : Nat) (usoPermanente : Bool) (reducao : Option Nat)
    (excecionalJustificado despachoDG : Bool) : Nat :=
  match reducao with
  | some r => if reducaoValida base r excecionalJustificado despachoDG
      then duracaoDobro r usoPermanente else duracaoDobro base usoPermanente
  | none => duracaoDobro base usoPermanente

/-- Every lawful duration lies between 50 % and 150 % of the anexo III period. -/
theorem duracao_limites (base : Nat) (u : Bool) (red : Option Nat) (e d : Bool) :
    base ≤ duracaoFinalDobro base u red e d ∧ duracaoFinalDobro base u red e d ≤ 3 * base := by
  unfold duracaoFinalDobro duracaoDobro reducaoValida
  cases red with
  | none => cases u <;> simp <;> omega
  | some r =>
    by_cases h : (e && d && decide (base ≤ 2 * r) && decide (r ≤ base)) = true
    · simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      simp only [h, decide_true, Bool.and_self, if_true]
      cases u <;> simp <;> omega
    · simp only [h]
      cases u <;> simp <;> omega

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The ceremonial uniform is distributed individually by despacho of the director-general. -/
def distribuiCerimonia (despachoDG : Bool) : Bool := despachoDG

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 3 (vigor 1900-01-01). The operational uniform is distributed individually whenever the worker exercises functions where the uniform is compulsory (art. 2). -/
def distribuiOperacional (usoObrigatorio : Bool) : Bool := usoObrigatorio

/-- Facts of a renewal request (art. 17 n.º 7). -/
structure Renovacao where
  dentroPrazoMapa : Bool        -- within the anexo III duration
  semCondicoes : Bool           -- not fit for presentation and use
  fortuitoOuForcaMaior : Bool
  acidente : Bool
  noExercicioOuPorCausa : Bool  -- occurred in or because of the functions
  confirmadoSuperior : Bool

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 7 (vigor 1900-01-01). Exception, narrow reading: "ocorrido no exercício das funções" qualifies every listed event. -/
def excecaoEstrita (x : Renovacao) : Bool :=
  (x.fortuitoOuForcaMaior || x.acidente) && x.noExercicioOuPorCausa && x.confirmadoSuperior

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 7 (vigor 1900-01-01). Exception, wide reading: only the accident must occur in service. -/
def excecaoAmpla (x : Renovacao) : Bool :=
  (x.fortuitoOuForcaMaior || (x.acidente && x.noExercicioOuPorCausa)) && x.confirmadoSuperior

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 7 (vigor 1900-01-01). Renewal within the map period of a piece unfit for use is borne by the worker unless the exception applies (parametrised by the reading). -/
def renovacaoACargoTrabalhador (excecao : Renovacao → Bool) (x : Renovacao) : Bool :=
  x.dentroPrazoMapa && x.semCondicoes && !excecao x

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 8 (vigor 1900-01-01). Where the exception applies the worker must report immediately; once the superior confirms, the superior requisitions the pieces. -/
def superiorRequisita (excecao : Renovacao → Bool) (x : Renovacao) (comunicado : Bool) : Bool :=
  x.dentroPrazoMapa && x.semCondicoes && excecao x && comunicado

/-- Source: Portaria 274/2022 [anexo] art. 17 n.º 6 (vigor 1900-01-01). A worker who was given a uniform may buy extra pieces at own expense by requisition. -/
def podeAdquirirExtra (uniformeDistribuido requisicao : Bool) : Bool := uniformeDistribuido && requisicao

/-- The wide reading is never stricter, and the two readings differ exactly for a fortuitous / force-majeure
event outside service that the superior confirms. -/
theorem renovacao_leituras_diferem :
    (∀ x, excecaoEstrita x = true → excecaoAmpla x = true) ∧
    (∀ x, excecaoEstrita x ≠ excecaoAmpla x ↔
      (x.fortuitoOuForcaMaior = true ∧ x.noExercicioOuPorCausa = false ∧ x.confirmadoSuperior = true)) := by
  constructor
  · intro x; cases x; simp [excecaoEstrita, excecaoAmpla]; decide +revert
  · intro x; cases x; simp [excecaoEstrita, excecaoAmpla]; decide +revert

/-- Without the superior's confirmation the worker always bears the renewal (both readings). -/
theorem sem_confirmacao_trabalhador_paga (x : Renovacao) (h1 : x.dentroPrazoMapa = true)
    (h2 : x.semCondicoes = true) (h3 : x.confirmadoSuperior = false) :
    renovacaoACargoTrabalhador excecaoEstrita x = true ∧
    renovacaoACargoTrabalhador excecaoAmpla x = true := by
  simp [renovacaoACargoTrabalhador, excecaoEstrita, excecaoAmpla, h1, h2, h3]

end Law.Acts.Portaria_274_2022.P007
