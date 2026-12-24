import Law.Common
import Law.Prazos.Counting

/-!
# Lei 39/2009 (violence, racism, xenophobia and intolerance in sports events): arts. 18–53

Part 2: video surveillance (18), access and permanence of spectators (22–24), the crimes of
Chapter III Section I (27–36), the coima frames and their modifiers (40–44), disciplinary
sanctions (46), transitional deadlines (50) and entry into force (53).

## Articles formalized
18 (n.ºs 1–8), 22 (n.ºs 1–7), 23 (n.ºs 1–5), 24 (n.ºs 1–4), 27, 28, 28-A, 29, 30, 31, 32, 33, 34-A,
35, 36, 40 (the whole table of frames and the modifiers of n.ºs 7–10), 41-A, 42, 43 (n.ºs 3, 8–13),
43-A, 44, 46 (n.ºs 1–7), 50, 53.

## Units and modelling choices
* Prison: ticks, 1 month = 120, 1 year = 1440, so "um quarto" and "metade" of every limit stated in
  whole months are exact, even when both are applied one after the other (×15/8). "Prisão até X" has the general minimum of one month (Código Penal, art. 41
  n.º 1, not restated as a Source here). The alternative fine is a flag; the aggravations of 28-A,
  29 and 33 are on "a pena de prisão" only, so the flag is left untouched.
* The Código Penal frames to which 28-A, 29 and 33 refer are parameters (`Frame`), not restated.
* Money: cents. A coima frame is a rational frame (`Moldura`, limits divided by `den`), so that the
  reductions by a third and a half and the raises by a third and a half are exact and commute.
* Judgement words ("simbologia adequada", "motivo não censurável", "especial gravidade",
  "valor elevado", "o agente for de censurar") are `Bool`/enum inputs.
* Days in this Lei are counted with the CC rule of the repository (start day excluded): `Date.addDays`,
  and for dias úteis `Law.Prazos.addC` over a calendar.
* Art. 50 n.º 2: "a época em que esse direito seja obtido" is read as the season whose start is
  given; the other reading (the first season in the new league) is one year later (`prazo50_leituras`).
* The DB text of art. 39-A n.º 1 prints no alínea i) or s) and prints j) twice, although art. 40
  cites i) and s). That is a defect of the DB text, not of the law, and is not reported.

## Findings (theorems)
* `n5_remete_n3_vazio`, `proprietario_leituras`: depends on the reading. Art. 40 n.º 5 puts in the 3
  000–100 000 € tier the acts «nos n.os 3 e 4 por referência às alíneas h), i) e k) do n.º 1» of
  art. 39-A, but art. 39-A n.º 3, on the owner of the recinto, refers only to alínea d).
  - «por referência às alíneas h), i) e k)» qualifies n.ºs 3 and 4: the entries for n.º 3 match no
    act, and the owner's act has no frame unless it is read as "the act of alínea d)" (6 000–200 000
    €);
  - it qualifies only n.º 4, which is the one that refers to «alíneas h), i), j) e k)» (j) is in n.º
    6): n.º 3 is whole in n.º 5, and the owner has the 3 000–100 000 € frame. No defect. This
    reading is not encoded in `escalaoDe`.
* `pagar_depois_do_quinto_dia`, `sumarissimo_leituras_dias`: depends on the reading. Art. 43-A n.º 6
  ends the decision on «A recusa ou o silêncio do arguido no prazo referido no número anterior»
  (five days) and also on «o não pagamento da coima no prazo de 10 dias após a notificação»; n.º 7
  makes it final with the compliance and the payment.
  - «silêncio» is any failure to answer by day 5: whoever says nothing and pays on days 6 to 10,
    within the period to pay, has already lost the decision (`sumarissimo_leituras_dias`: days 0
    to 5 against days 0 to 10);
  - the payment within the 10 days is an acceptance, so there is no silence. No defect.

## Observations (not claimed as errors)
* `leituras18_diferem`: art. 18 n.º 1 read as "all professional spectacles, and the non-professional
  ones of risk level 1" differs from the plain reading only for professional spectacles of lower risk.
* `area_implica_lado`, `lado_nao_area`: "dimensão superior a 1 m por 1 m" by side or by area.
* `sobreposicao_22_23`, `competentes_leituras`: art. 23 n.º 3 l) makes every condition of art. 22 an
  n.º 3 case, so 22 n.º 1 c) and d) (also in n.º 2) have two removal rules.
* `autorizadores_diferem`: one authorizer in art. 24 n.º 2, two in art. 22 n.º 7.
* `tentativa_*`: which attempts are punishable (explicit clause or Código Penal art. 23).
* `agrava33_leituras`, `deslocacao_fora_33_2`: art. 33 n.º 2 stacked on or replacing n.º 1; a
  journey to a match is in n.º 1 but not in n.º 2.
* `cautelar_43_9_vs_42_1`: the interim ban of 43 n.º 9 omits alínea l), which 42 n.º 1 includes.
* `portas_fechadas_tetos`: 41-A n.º 3 allows closed doors "até ao limite de uma época", 42 n.º 3 up
  to 12 spectacles, for overlapping promoter offences.
* `proibicao_36_continua`: art. 36 n.º 1 b) bars every recinto in the 30 days before any spectacle.
* `sumarissimo_abaixo_do_minimo`: a coima of art. 43-A is below the minimum of the frame.
* `sumarissimo_leituras`: the cap of art. 43-A n.º 1, two thirds of the minimum «da moldura
  abstratamente prevista», by the frame of the tier or by the frame with the circumstances.
* `n7_n8_leituras`: stacking of n.ºs 7 and 8 of art. 40 as factors (×3) or as additions (×2,5).

## Left out
Art. 18 n.º 2 evidential use of the records (no actor named); art. 23 n.º 1 conduct conditions as
facts (only their consequences are modelled); art. 43 n.ºs 1, 2, 4–7 (competence, revoked, communications);
art. 46 n.º 8 (regulation by the Government); art. 35 n.º 8 beyond the `imprescindivel` input.
-/

namespace Law.Acts.Lei_39_2009.P002

open Law Law.Prazos

/-! ## Units -/

/-- One month of prison in ticks. -/
def month : Nat := 120
/-- One year of prison in ticks. -/
def year : Nat := 1440

/-- A prison frame with a flag for an alternative fine ("ou com pena de multa"). -/
structure Frame where
  lo : Nat
  hi : Nat
  multa : Bool
  deriving DecidableEq, Repr

/-- "Prisão até `hi`": the general minimum of one month applies. -/
def Frame.ate (hi : Nat) (multa : Bool) : Frame := ⟨month, hi, multa⟩

/-- The three situations that recur in the Lei: inside the recinto during a spectacle, in an event
related to the sporting phenomenon, travelling to or from a spectacle. -/
inductive Ctx | recinto | acontecimento | deslocacao
  deriving DecidableEq, Repr

/-! ## Art. 18 — videovigilância -/

/-- Source: Lei 39/2009 [corpo] art. 18 n.º 1 (vigor 2023-09-09). The promoter must install the system when the
spectacle is of risk level 1 (plain reading: "de natureza profissional ou não profissional considerados
de risco elevado de nível 1", the qualifier governs both natures). -/
def deveInstalar (_profissional risco1 : Bool) : Bool := risco1

/-- The other reading: every professional spectacle, and the non-professional ones of risk level 1. -/
def deveInstalarB (profissional risco1 : Bool) : Bool := profissional || risco1

/-- The two readings differ exactly for professional spectacles that are not of risk level 1. -/
theorem leituras18_diferem :
    ∀ p r : Bool, deveInstalar p r ≠ deveInstalarB p r ↔ (p = true ∧ r = false) := by decide

/-- What the installed system must be (n.º 1 and n.º 8). -/
structure Sistema where
  controloVisualTodoRecintoEAnel : Bool
  camarasComGravacaoImagemSom : Bool
  imprimeFotogramas : Bool
  perfeitasCondicoes : Bool
  protecaoDados : Bool
  requisitosSegurancaPrivada : Bool
  requisitosInstalacoesDesportivas : Bool

/-- Source: Lei 39/2009 [corpo] art. 18 n.ºs 1, 8 (vigor 2023-09-09). The system is as required: full visual
control of recinto and perimeter, cameras recording image and sound, stills, kept in perfect condition,
data protection respected, the technical requirements of private security and of sports facilities. -/
def sistemaConforme (s : Sistema) : Bool :=
  s.controloVisualTodoRecintoEAnel && s.camarasComGravacaoImagemSom && s.imprimeFotogramas &&
  s.perfeitasCondicoes && s.protecaoDados && s.requisitosSegurancaPrivada &&
  s.requisitosInstalacoesDesportivas

/-- Retention period of the records, in days. -/
def retencaoDias : Nat := 45

/-- Source: Lei 39/2009 [corpo] art. 18 n.º 2 (vigor 2023-09-09). Recording is compulsory from the opening to the
closing of the recinto: the recording covers the whole interval (instants as any common unit). -/
def gravacaoCompleta (abertura encerramento gravIni gravFim : Nat) : Bool :=
  decide (gravIni ≤ abertura) && decide (encerramento ≤ gravFim)

/-- Source: Lei 39/2009 [corpo] art. 18 n.º 2 (vigor 2023-09-09). A record must be kept for 45 days, and longer if used. -/
def deveConservar (diasDesdeGravacao : Nat) (utilizado : Bool) : Bool :=
  decide (diasDesdeGravacao ≤ retencaoDias) || utilizado

/-- Source: Lei 39/2009 [corpo] art. 18 n.º 2 (vigor 2023-09-09). After 45 days an unused record is destroyed. -/
def deveDestruir (diasDesdeGravacao : Nat) (utilizado : Bool) : Bool :=
  decide (retencaoDias < diasDesdeGravacao) && !utilizado

/-- Keeping and destroying are exact opposites: no gap and no overlap. -/
theorem conservar_ou_destruir (d : Nat) (u : Bool) : deveConservar d u = !deveDestruir d u := by
  unfold deveConservar deveDestruir
  by_cases h : d ≤ retencaoDias
  · have h' : ¬ retencaoDias < d := by omega
    simp [h, h']
  · have h' : retencaoDias < d := by omega
    simp [h, h']

/-- The notice of n.ºs 3 and 4. -/
structure Aviso where
  textoPrescrito : Bool
  bemVisivel : Bool
  simbologiaAdequada : Bool
  /-- foreign languages used, chosen among the official languages of the international body -/
  linguasEstrangeiras : Nat

/-- Source: Lei 39/2009 [corpo] art. 18 n.ºs 3, 4 (vigor 2023-09-09). The notice has the prescribed wording, is well visible, has symbols,
and is translated into at least one foreign official language of the international body. -/
def avisoConforme (a : Aviso) : Bool :=
  a.textoPrescrito && a.bemVisivel && a.simbologiaAdequada && decide (1 ≤ a.linguasEstrangeiras)

/-- Who may use the system or its images. -/
inductive Entidade | promotor | forcasSeguranca | apcvd | organizador
  deriving DecidableEq, Repr

/-- What for. -/
inductive Fim | protecao | instrucaoContraordenacao | disciplinar
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 18 n.ºs 1, 5, 6, 7 (vigor 2023-09-09). Use provided for: the promoter for the protection of people
and goods (n.º 1), the security forces in the same terms (n.º 5) and for misdemeanour files (n.º 6), the APCVD
for misdemeanour files (n.º 6), the competition organizer exclusively for disciplinary purposes (n.º 7). -/
def previsto18 : Entidade → Fim → Bool
  | .promotor, .protecao => true
  | .forcasSeguranca, .protecao => true
  | .forcasSeguranca, .instrucaoContraordenacao => true
  | .apcvd, .instrucaoContraordenacao => true
  | .organizador, .disciplinar => true
  | _, _ => false

/-- The organizer's access is exclusively disciplinary. -/
theorem organizador_so_disciplinar : ∀ f, previsto18 .organizador f = true → f = .disciplinar := by
  intro f; cases f <;> decide

/-- Source: Lei 39/2009 [corpo] art. 18 n.º 7 (vigor 2023-09-09). The organizer must also respect data protection
and keep the records reserved (n.º 7), without prejudice to the retention rule. -/
def acessoOrganizadorLicito (protecaoDados reservaAssegurada : Bool) (f : Fim) : Bool :=
  previsto18 .organizador f && protecaoDados && reservaAssegurada

/-! ## Art. 22 — access conditions -/

/-- A spectator at the gate. Alcohol is the blood level in hundredths of g/l (0,8 g/l = 80). -/
structure Espectador where
  ingressoValido : Bool
  docComFoto : Bool
  cumpreRegulamento : Bool
  taxaAlcoolCg : Nat
  sobInfluenciaOutras : Bool
  aceitaTestes : Bool
  trazObjetosProibidos : Bool
  ostentaMensagemOfensiva : Bool
  praticaAtosViolentos : Bool
  consenteRevista : Bool
  consenteImagemSom : Bool
  ocultaRosto : Bool
  sujeitoInterdicao : Bool
  /-- the failures of b), d), g) concern only objects that are aids of people with disabilities -/
  soAuxiliaresDeficiencia : Bool

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 2 (vigor 2023-09-09). Under the influence of alcohol: at least 0,8 g/l. -/
def influenciaAlcool (taxaCg : Nat) : Bool := decide (80 ≤ taxaCg)

/-- The alíneas of art. 22 n.º 1. -/
def alineas22 : List Char := ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j']

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 1 (vigor 2023-09-09). The spectator meets condition `c` of n.º 1. -/
def cumpre22 (e : Espectador) : Char → Bool
  | 'a' => e.ingressoValido && e.docComFoto
  | 'b' => e.cumpreRegulamento
  | 'c' => !influenciaAlcool e.taxaAlcoolCg && !e.sobInfluenciaOutras && e.aceitaTestes
  | 'd' => !e.trazObjetosProibidos
  | 'e' => !e.ostentaMensagemOfensiva
  | 'f' => !e.praticaAtosViolentos
  | 'g' => e.consenteRevista
  | 'h' => e.consenteImagemSom
  | 'i' => !e.ocultaRosto
  | 'j' => !e.sujeitoInterdicao
  | _ => true

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 3 (vigor 2023-09-09). Failures of b), d), g) that concern aids of people with disabilities do not bar access. -/
def excecaoN3 (c : Char) : Bool := c == 'b' || c == 'd' || c == 'g'

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 3 (vigor 2023-09-09). Access is barred to whoever fails any condition of n.º 1, except for that exception. -/
def acessoVedado (e : Espectador) : Bool :=
  alineas22.any fun c => !cumpre22 e c && !(excecaoN3 c && e.soAuxiliaresDeficiencia)

/-- Alcohol cliff: 0,79 g/l is not influence, 0,80 g/l is. -/
theorem alcool_limiar : influenciaAlcool 79 = false ∧ influenciaAlcool 80 = true := by decide

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 4 (vigor 2023-09-09). The security forces test whoever shows signs of influence, violent behaviour or
endangers safety. -/
def deveTestar (indicios violento poePerigo : Bool) : Bool := indicios || violento || poePerigo

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 5 (vigor 2023-09-09). Whoever refuses the test, or tests positive, may neither enter nor stay. -/
def vedadoPorTeste (recusou positivo : Bool) : Bool := recusou || positivo

/-- How "dimensão superior a 1 m por 1 m" is read. -/
inductive Leitura | porLado | porArea
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 6 b), c) (vigor 2023-09-09). A flag of sides `a` × `b` (cm) exceeds 1 m by 1 m: some side over 100 cm, or area over 1 m². -/
def excede1x1 : Leitura → Nat → Nat → Bool
  | .porLado, a, b => decide (100 < a) || decide (100 < b)
  | .porArea, a, b => decide (10000 < a * b)

/-- Whoever exceeds by area exceeds by side. -/
theorem area_implica_lado (a b : Nat) : excede1x1 .porArea a b = true → excede1x1 .porLado a b = true := by
  simp only [excede1x1, Bool.or_eq_true, decide_eq_true_eq]
  intro h
  by_cases h1 : 100 < a
  · exact Or.inl h1
  · by_cases h2 : 100 < b
    · exact Or.inr h2
    · exfalso
      have := Nat.mul_le_mul (Nat.not_lt.mp h1) (Nat.not_lt.mp h2)
      omega

/-- A 150 × 60 cm banner is over by side and not by area. -/
theorem lado_nao_area : excede1x1 .porLado 150 60 = true ∧ excede1x1 .porArea 150 60 = false := by decide

/-- A banner or similar accessory. -/
structure Adereco where
  a : Nat
  b : Nat
  podeServirCoreografia : Bool
  destinadoAAglomerar : Bool
  conjuntoA : Nat
  conjuntoB : Nat

/-- Source: Lei 39/2009 [corpo] art. 22 n.º 6 (vigor 2023-09-09). Barred accessory in professional competitions: b) over 1 × 1 and usable in choreography,
c) up to 1 × 1 but meant to be aggregated into a whole over 1 × 1. -/
def vedadoAdereco (L : Leitura) (x : Adereco) : Bool :=
  (excede1x1 L x.a x.b && x.podeServirCoreografia) ||
  (!excede1x1 L x.a x.b && x.destinadoAAglomerar && excede1x1 L x.conjuntoA x.conjuntoB)

/-- Source: Lei 39/2009 [corpo] art. 22 n.ºs 6, 7 (vigor 2023-09-09). Item barred at the gate: only in professional competitions, noise instruments (a)
and accessories (b, c), unless approved under 16-A, or the generalized choreography of n.º 7 promoted by the
promoter or the organizer and previously authorized by the promoter and by the security forces. -/
def vedado22_6 (L : Leitura) (profissional : Bool) (instrumentoRuido : Bool) (x : Adereco)
    (autorizadoNo16A coreografiaGeneralizada promovidaPorPromotorOuOrganizador autorizPromotor autorizForcas : Bool) : Bool :=
  profissional && !autorizadoNo16A &&
    (instrumentoRuido || (vedadoAdereco L x &&
      !(coreografiaGeneralizada && promovidaPorPromotorOuOrganizador && autorizPromotor && autorizForcas)))

/-! ## Art. 23 — permanence -/

/-- A condition: article (22 or 23) and alínea of its n.º 1. -/
abbrev Alinea := Nat × Char

/-- Source: Lei 39/2009 [corpo] art. 23 n.º 2 (vigor 2023-09-09). Failures that imply removal by the security forces. -/
def remocao2 : List Alinea :=
  [(23, 'a'), (23, 'c'), (23, 'd'), (23, 'e'), (23, 'h'), (23, 'i'), (23, 'j'), (23, 'm'), (22, 'c'), (22, 'd')]

/-- Source: Lei 39/2009 [corpo] art. 23 n.º 3 (vigor 2023-09-09). Failures that imply removal by the security forces, the assistants present or the security manager. -/
def remocao3 : List Alinea :=
  [(23, 'b'), (23, 'f'), (23, 'g'), (23, 'k'), (23, 'l'), (22, 'a'), (22, 'b'), (22, 'e'), (22, 'f')]

/-- Who removes. -/
inductive Agente | forcasSeguranca | assistente | gestorSeguranca
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 23 n.º 3 (vigor 2023-09-09). Who may remove under n.º 3: the forces; the assistants if present; the manager only
if neither is on the spot. -/
def competentes3 (forcasPresentes assistentesPresentes : Bool) : List Agente :=
  [Agente.forcasSeguranca] ++ (if assistentesPresentes then [Agente.assistente] else []) ++
    (if !forcasPresentes && !assistentesPresentes then [Agente.gestorSeguranca] else [])

/-- Art. 23 n.º 1 l) makes every condition of art. 22 also a failure of l). -/
def violacoes (c : Alinea) : List Alinea := if c.1 = 22 then [c, (23, 'l')] else [c]

/-- Source: Lei 39/2009 [corpo] art. 23 n.ºs 2, 3 (vigor 2023-09-09). Literal reading: every rule that lists a violation applies; the removers are the union. -/
def competentesUniao (c : Alinea) (fp ap : Bool) : List Agente :=
  let v := violacoes c
  (if v.any (· ∈ remocao2) then [Agente.forcasSeguranca] else []) ++
  (if v.any (· ∈ remocao3) then competentes3 fp ap else [])

/-- Reading by specificity: a condition listed in n.º 2 stays in n.º 2. -/
def competentesEspecial (c : Alinea) (fp ap : Bool) : List Agente :=
  if c ∈ remocao2 then [Agente.forcasSeguranca] else competentesUniao c fp ap

/-- Every alínea of 23 n.º 1 is in exactly one of n.º 2 and n.º 3. -/
theorem remocao_23_particao :
    ∀ c ∈ ['a','b','c','d','e','f','g','h','i','j','k','l','m'],
      ((23, c) ∈ remocao2) ≠ ((23, c) ∈ remocao3) := by decide

/-- Alíneas of art. 22 n.º 1 that no n.º 2 or n.º 3 lists by name: g, h, i, j. -/
theorem alineas22_sem_regra_propria :
    alineas22.filter (fun c => !((22, c) ∈ remocao2 || (22, c) ∈ remocao3)) = ['g', 'h', 'i', 'j'] := by decide

/-- 22 n.º 1 c) and d) are in n.º 2 and, through l), also in n.º 3. -/
theorem sobreposicao_22_23 :
    ((22, 'c') ∈ remocao2 ∧ (23, 'l') ∈ remocao3) ∧ ((22, 'd') ∈ remocao2 ∧ (23, 'l') ∈ remocao3) := by decide

/-- The union reading lets an assistant remove someone who failed 22 n.º 1 c); the specific reading does not. -/
theorem competentes_leituras :
    Agente.assistente ∈ competentesUniao (22, 'c') true true ∧
    Agente.assistente ∉ competentesEspecial (22, 'c') true true := by decide

/-- Source: Lei 39/2009 [corpo] art. 23 n.ºs 4, 5 (vigor 2023-09-09). In professional competitions, noise instruments and accessories over (or aggregated over)
1 × 1 that are not the clubs' responsibility are barred in the recinto; the breach (and that of 22 n.º 6) means
removal by the security forces or the assistants present. -/
def vedado23_4 (L : Leitura) (profissional instrumentoRuido : Bool) (x : Adereco) (daResponsabilidadeDosClubes : Bool) : Bool :=
  profissional && (instrumentoRuido ||
    ((excede1x1 L x.a x.b && x.podeServirCoreografia && !daResponsabilidadeDosClubes) ||
     (!excede1x1 L x.a x.b && x.destinadoAAglomerar && excede1x1 L x.conjuntoA x.conjuntoB)))

/-- Source: Lei 39/2009 [corpo] art. 23 n.º 5 (vigor 2023-09-09). Who removes for breach of 23 n.º 4 and 22 n.º 6. -/
def competentes5 (assistentesPresentes : Bool) : List Agente :=
  [Agente.forcasSeguranca] ++ (if assistentesPresentes then [Agente.assistente] else [])

/-- 23 n.º 4 b) excludes accessories that are the clubs' responsibility; 22 n.º 6 b) has no such words. -/
theorem p22_p23_diferem (a : Adereco) (h1 : a.podeServirCoreografia = true) (h2 : excede1x1 .porLado a.a a.b = true) :
    vedado23_4 .porLado true false a true = false ∧ vedadoAdereco .porLado a = true := by
  simp [vedado23_4, vedadoAdereco, h1, h2]

/-! ## Art. 24 — organized supporters groups -/

/-- A use by a registered supporters group. -/
structure UsoGOA where
  registadoArt14 : Bool
  /-- the spectacle falls under the zones of 16-A (then 24 does not apply) -/
  abrangidoPor16A : Bool
  ehInstrumentoRuido : Bool
  amplificadoComEnergiaExterna : Bool
  bandeiraMaiorQue1x1 : Bool
  emCoreografiaDeApoio : Bool
  naZonaDoArt16SemExcederLimites : Bool
  haPoliciamento : Bool
  autorizPromotor : Bool
  autorizForcas : Bool

/-- Source: Lei 39/2009 [corpo] art. 24 n.º 2 (vigor 2023-09-09). Who must authorize: the promoter if there is no policing, the security forces if there is. -/
def autorizadorN2 (haPoliciamento : Bool) : Entidade :=
  if haPoliciamento then Entidade.forcasSeguranca else Entidade.promotor

/-- Source: Lei 39/2009 [corpo] art. 24 n.º 2 (vigor 2023-09-09). The prior authorization is given by the competent one. -/
def autorizado24 (u : UsoGOA) : Bool := if u.haPoliciamento then u.autorizForcas else u.autorizPromotor

/-- Source: Lei 39/2009 [corpo] art. 24 n.º 1 (vigor 2023-09-09). Use allowed to a registered group where 16-A does not apply, with authorization: noise instruments not
externally amplified; flags over 1 × 1 in choreography and within the zones. `aeAmbos` reads the conditions a) and b) as
governing instruments as well as flags (if false, only the flags). -/
def usoPermitido24 (aeAmbos : Bool) (u : UsoGOA) : Bool :=
  u.registadoArt14 && !u.abrangidoPor16A && autorizado24 u &&
  (!u.ehInstrumentoRuido || (!u.amplificadoComEnergiaExterna &&
      (!aeAmbos || (u.emCoreografiaDeApoio && u.naZonaDoArt16SemExcederLimites)))) &&
  (!u.bandeiraMaiorQue1x1 || (u.emCoreografiaDeApoio && u.naZonaDoArt16SemExcederLimites))

/-- Source: Lei 39/2009 [corpo] art. 24 n.º 3 (vigor 2023-09-09). In covered venues the promoter may impose conditions on noise instruments (health and well-being, noise law). -/
def condicoesImpostasCobertos (recintoCoberto condicoesProtegemSaude : Bool) : Bool :=
  recintoCoberto && condicoesProtegemSaude

/-- Source: Lei 39/2009 [corpo] art. 24 n.º 4 (vigor 2023-09-09). Breach: removal (by forces, assistants, or the manager as in 23 n.º 3) and seizure of the instruments. -/
def consequencias24 (violou fp ap : Bool) : List Agente × Bool :=
  if violou then (competentes3 fp ap, true) else ([], false)

/-- One authorizer in 24 n.º 2; both promoter and forces in 22 n.º 7. -/
theorem autorizadores_diferem :
    (∀ h, autorizadorN2 h ≠ Entidade.promotor ∨ autorizadorN2 h ≠ Entidade.forcasSeguranca) ∧
    autorizadorN2 true = Entidade.forcasSeguranca ∧ autorizadorN2 false = Entidade.promotor := by decide

/-- The two readings of the conditions a) and b) differ for an instrument used outside choreographies. -/
theorem leituras24_instrumento :
    usoPermitido24 false ⟨true, false, true, false, false, false, false, false, true, false⟩ = true ∧
    usoPermitido24 true ⟨true, false, true, false, false, false, false, false, true, false⟩ = false := by decide


/-! ## Chapter III, Section I — crimes -/

/-- Source: Lei 39/2009 [corpo] art. 27 n.º 1 (vigor 2023-09-09). Selling or distributing for sale in breach of the issuing and sale system, or without express
prior authorization of the organizer. -/
def pratica27 (violaSistemaEmissaoVenda semAutorizacaoOrganizador : Bool) : Bool :=
  violaSistemaEmissaoVenda || semAutorizacaoOrganizador

/-- Source: Lei 39/2009 [corpo] art. 27 n.º 1 (vigor 2023-09-09). Prison up to 3 years or fine. -/
def frame27 : Frame := Frame.ate (3 * year) true

/-- Source: Lei 39/2009 [corpo] art. 27 n.º 2 (vigor 2023-09-09). The attempt is punishable. -/
def tentativa27 : Bool := true

/-- Source: Lei 39/2009 [corpo] art. 28 n.º 1 (vigor 2023-09-09). Selling so as to cause overcrowding, or with intent of a patrimonial advantage without
being authorized (the authorization qualifies the second limb only). -/
def pratica28n1 (provocaSobrelotacao intencaoVantagem autorizado : Bool) : Bool :=
  provocaSobrelotacao || (intencaoVantagem && !autorizado)

/-- Source: Lei 39/2009 [corpo] art. 28 n.ºs 1, 3 (vigor 2023-09-09). Up to 3 years or fine; 1 to 4 years (no fine) if overcrowding results. -/
def frame28 (sobrelotacaoResultou : Bool) : Frame :=
  if sobrelotacaoResultou then ⟨year, 4 * year, false⟩ else Frame.ate (3 * year) true

/-- Source: Lei 39/2009 [corpo] art. 28 n.º 2 (vigor 2023-09-09). The attempt (of n.º 1) is punishable. -/
def tentativa28 : Bool := true

/-- Overcrowding that results raises both limits and removes the fine. -/
theorem sobrelotacao_agrava :
    (frame28 false).lo ≤ (frame28 true).lo ∧ (frame28 false).hi ≤ (frame28 true).hi ∧
    (frame28 true).multa = false ∧ (frame28 false).multa = true := by decide

/-- Arts. 27 and 28 n.º 1 overlap: same frame, and a sale without any authorization with profit intent is both. -/
theorem sobreposicao_27_28 :
    frame27 = frame28 false ∧ pratica27 false true = true ∧ pratica28n1 false true false = true := by decide

/-- A qualification of the Código Penal penalty: "agravada em um quarto" or "em metade" in both limits. -/
inductive Agrav | quarto | metade
  deriving DecidableEq, Repr

/-- Numerator and denominator of the factor. -/
def Agrav.fator : Agrav → Nat × Nat
  | .quarto => (5, 4)
  | .metade => (3, 2)

/-- Apply an aggravation to the prison limits (the alternative fine, if any, is not touched). -/
def Agrav.aplicar (g : Agrav) (f : Frame) : Frame :=
  ⟨f.lo * g.fator.1 / g.fator.2, f.hi * g.fator.1 / g.fator.2, f.multa⟩

/-- For limits in whole months the aggravations are exact. -/
theorem quarto_exato (n m : Nat) (b : Bool) :
    Agrav.quarto.aplicar ⟨n * month, m * month, b⟩ = ⟨n * 150, m * 150, b⟩ := by
  simp [Agrav.aplicar, Agrav.fator, month]
  omega

theorem metade_exato (n m : Nat) (b : Bool) :
    Agrav.metade.aplicar ⟨n * month, m * month, b⟩ = ⟨n * 180, m * 180, b⟩ := by
  simp [Agrav.aplicar, Agrav.fator, month]
  omega

/-- An aggravation never lowers a limit. -/
theorem agrava_nao_baixa (g : Agrav) (f : Frame) : f.lo ≤ (g.aplicar f).lo ∧ f.hi ≤ (g.aplicar f).hi := by
  cases g <;> simp [Agrav.aplicar, Agrav.fator] <;> omega

/-- The aggravation of a quarter stays within the 25-year ceiling of the Código Penal iff the base maximum is
at most 20 years. -/
theorem quarto_teto_iff (f : Frame) : (Agrav.quarto.aplicar f).hi ≤ 25 * year ↔ f.hi ≤ 20 * year := by
  simp [Agrav.aplicar, Agrav.fator, year]
  omega

/-- The aggravation of a half stays within 25 years iff the base maximum is at most 16 years 8 months. -/
theorem metade_teto_iff (f : Frame) : (Agrav.metade.aplicar f).hi ≤ 25 * year ↔ f.hi ≤ 16 * year + 8 * month := by
  simp [Agrav.aplicar, Agrav.fator, year, month]
  omega

/-- Source: Lei 39/2009 [corpo] art. 28-A (vigor 2023-09-09). Property crimes (Código Penal 203, 204, 209, 210) by someone in a group of at least two, in one of the
three situations: the prison is aggravated by a quarter. -/
def agrava28A (artCP nGrupo : Nat) (c : Option Ctx) : Option Agrav :=
  if [203, 204, 209, 210].contains artCP && decide (2 ≤ nGrupo) && c.isSome then some .quarto else none

/-- Source: Lei 39/2009 [corpo] art. 29 n.º 1 (vigor 2023-09-09). Damage (Código Penal 212, 213, 214) by someone in a group of at least two, in one of the three situations:
a quarter. -/
def agrava29 (artCP nGrupo : Nat) (c : Option Ctx) : Option Agrav :=
  if [212, 213, 214].contains artCP && decide (2 ≤ nGrupo) && c.isSome then some .quarto else none

/-- Source: Lei 39/2009 [corpo] art. 33 n.º 1 (vigor 2023-09-09). Offences against the person (Código Penal 143, 144, 145) in the context of the spectacle, journey or event: a quarter. -/
def agrava33_1 (artCP : Nat) (c : Option Ctx) : Option Agrav :=
  if [143, 144, 145].contains artCP && c.isSome then some .quarto else none

/-- Source: Lei 39/2009 [corpo] art. 33 n.º 2 (vigor 2023-09-09). The same crimes inside the recinto during a spectacle, or in an event, against sports agents, media,
security forces, stewards or others responsible for safety, in or because of their functions: a half. -/
def agrava33_2 (artCP : Nat) (c : Option Ctx) (vitimaProtegida noExercicioOuPorCausa : Bool) : Option Agrav :=
  if [143, 144, 145].contains artCP && (c == some .recinto || c == some .acontecimento) &&
      vitimaProtegida && noExercicioOuPorCausa then some .metade else none

/-- Source: Lei 39/2009 [corpo] art. 33 n.ºs 1, 2 (vigor 2023-09-09). The penalty. `empilha`: n.º 2 is applied on top of n.º 1 (×15/8); otherwise it replaces it (×3/2). -/
def frame33 (empilha : Bool) (base : Frame) (artCP : Nat) (c : Option Ctx) (vit noEx : Bool) : Frame :=
  match agrava33_2 artCP c vit noEx, agrava33_1 artCP c with
  | some g2, some g1 => if empilha then g2.aplicar (g1.aplicar base) else g2.aplicar base
  | some g2, none => g2.aplicar base
  | none, some g1 => g1.aplicar base
  | none, none => base

/-- The two readings of n.º 2 against n.º 1 differ for an assault on a steward inside the recinto. -/
theorem agrava33_leituras :
    frame33 true ⟨12 * month, 36 * month, false⟩ 143 (some .recinto) true true ≠
    frame33 false ⟨12 * month, 36 * month, false⟩ 143 (some .recinto) true true := by decide

/-- A journey to or from a match is in n.º 1 but never in n.º 2: a police officer assaulted on the way gets only a quarter. -/
theorem deslocacao_fora_33_2 (a : Nat) (v e : Bool) :
    agrava33_2 a (some .deslocacao) v e = none ∧
    (a = 143 → agrava33_1 a (some .deslocacao) = some .quarto) := by
  constructor
  · simp [agrava33_2]
  · intro h; subst h; decide

/-- Source: Lei 39/2009 [corpo] art. 30 n.º 1 (vigor 2023-09-09). Taking part in a brawl of two or more people, being in a group of at least two, in one of the three
situations, unless the motive is not censurable (n.º 4, for instance reacting to an attack, defending another, separating). -/
def rixaPunivel (nGrupo nRixa : Nat) (c : Option Ctx) (motivoNaoCensuravel : Bool) : Bool :=
  decide (2 ≤ nGrupo) && decide (2 ≤ nRixa) && c.isSome && !motivoNaoCensuravel

/-- Result of the brawl. -/
inductive ResRixa | nenhum | simplesOuAlarme | morteOuGrave
  deriving DecidableEq, Repr

/-- The worst result that occurred. -/
def resRixa (morteOuGrave ofensaSimplesOuAlarme : Bool) : ResRixa :=
  if morteOuGrave then .morteOuGrave else if ofensaSimplesOuAlarme then .simplesOuAlarme else .nenhum

/-- Source: Lei 39/2009 [corpo] art. 30 n.ºs 1, 3 (vigor 2023-09-09). Up to 1 year or fine; death or grave offence: up to 4 years; simple offence or alarm: up to 3 years or fine. -/
def frameRixa : ResRixa → Frame
  | .nenhum => Frame.ate year true
  | .simplesOuAlarme => Frame.ate (3 * year) true
  | .morteOuGrave => Frame.ate (4 * year) false

/-- Source: Lei 39/2009 [corpo] art. 30 n.º 2 (vigor 2023-09-09). The attempt is punishable. -/
def tentativa30 : Bool := true

/-- The frames grow with the result. -/
theorem frameRixa_cresce :
    (frameRixa .nenhum).hi ≤ (frameRixa .simplesOuAlarme).hi ∧
    (frameRixa .simplesOuAlarme).hi ≤ (frameRixa .morteOuGrave).hi := by decide

/-- Source: Lei 39/2009 [corpo] art. 31 (vigor 2023-09-09). Throwing objects or liquid in one of the three situations, creating danger for the life or physical integrity of another. -/
def pratica31 (c : Option Ctx) (arremessou criouPerigo : Bool) : Bool := c.isSome && arremessou && criouPerigo

/-- Source: Lei 39/2009 [corpo] art. 31 (vigor 2023-09-09). Prison up to 4 years (no alternative fine). -/
def frame31 : Frame := Frame.ate (4 * year) false

/-- Source: Lei 39/2009 [corpo] art. 32 n.º 1 (vigor 2023-09-09). During a spectacle, invading the playing area or reaching zones closed to the public, thereby disturbing its normal course. -/
def pratica32_1 (duranteEspetaculo invadiuOuAcedeu perturbou : Bool) : Bool :=
  duranteEspetaculo && invadiuOuAcedeu && perturbou

/-- Source: Lei 39/2009 [corpo] art. 32 n.º 1 (vigor 2023-09-09). Up to 2 years or fine. -/
def frame32_1 : Frame := Frame.ate (2 * year) true

/-- Source: Lei 39/2009 [corpo] art. 32 n.º 2 (vigor 2023-09-09). Entering or staying in training or stage areas without consent. -/
def pratica32_2 (naAreaTreinoOuEstagio comConsentimento : Bool) : Bool := naAreaTreinoOuEstagio && !comConsentimento

/-- Source: Lei 39/2009 [corpo] art. 32 n.º 2 (vigor 2023-09-09). Up to 6 months or fine. -/
def frame32_2 : Frame := Frame.ate (6 * month) true

/-- The crimes with a plain frame. -/
inductive Crime | c27 | c28n1 | c28n3 | c30n1 | c30n3a | c30n3b | c31 | c32n1 | c32n2
  | c34An1 | c34An2 | c34An3a | c34An3b
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 34-A n.ºs 1, 2 (vigor 2023-09-09). Supporting an organized group in breach of 14 n.º 2, or outside the protocol of 14 n.º 3 (or n.ºs 3 and 10), or without a
protocol: up to 1 year. -/
def frame34A_base : Frame := Frame.ate year false

/-- How valuable the support was ("valor elevado" and "valor consideravelmente elevado" are not defined in this Lei). -/
inductive ValorApoio | normal | elevado | consideravelmenteElevado
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 34-A n.º 3 (vigor 2023-09-09). Up to 2 years if the support is of high value, up to 3 years if considerably high. -/
def frame34A : ValorApoio → Frame
  | .normal => frame34A_base
  | .elevado => Frame.ate (2 * year) false
  | .consideravelmenteElevado => Frame.ate (3 * year) false

/-- Source: Lei 39/2009 [corpo] art. 34-A n.ºs 1, 2 (vigor 2023-09-09). The conduct: support in breach of 14 n.º 2, or outside the protocol, or without protocol. -/
def pratica34A (violaN2Art14 foraDoProtocolo semProtocolo : Bool) : Bool := violaN2Art14 || foraDoProtocolo || semProtocolo

theorem frame34A_cresce : (frame34A .normal).hi ≤ (frame34A .elevado).hi ∧
    (frame34A .elevado).hi ≤ (frame34A .consideravelmenteElevado).hi := by decide

/-- The frame of each crime. -/
def Crime.frame : Crime → Frame
  | .c27 => frame27
  | .c28n1 => frame28 false
  | .c28n3 => frame28 true
  | .c30n1 => frameRixa .nenhum
  | .c30n3a => frameRixa .morteOuGrave
  | .c30n3b => frameRixa .simplesOuAlarme
  | .c31 => frame31
  | .c32n1 => frame32_1
  | .c32n2 => frame32_2
  | .c34An1 => frame34A .normal
  | .c34An2 => frame34A .normal
  | .c34An3a => frame34A .elevado
  | .c34An3b => frame34A .consideravelmenteElevado

/-- Attempt clauses written in the Lei: 27 n.º 2, 28 n.º 2, 30 n.º 2. -/
def Crime.clausulaTentativa : Crime → Bool
  | .c27 => tentativa27
  | .c28n1 => tentativa28
  | .c30n1 => tentativa30
  | _ => false

/-- General rule (Código Penal 23 n.º 1): the attempt is punishable only if the consummated crime carries
a penalty over 3 years of prison. -/
def tentativaGeral (f : Frame) : Bool := decide (3 * year < f.hi)

/-- The attempt of a crime is punishable by a clause or by the general rule. -/
def Crime.tentativaPunivel (c : Crime) : Bool := c.clausulaTentativa || tentativaGeral c.frame

/-- Every written clause is needed: without it the general rule would not make the attempt punishable,
(the n.º 2 clause of art. 30 follows n.º 1 only). -/
theorem tentativa_clausulas_necessarias :
    ∀ c ∈ [Crime.c27, .c28n1, .c30n1], c.clausulaTentativa = true ∧ tentativaGeral c.frame = false := by decide

/-- Art. 30 n.º 3 a) (4 years) would be punishable even without the clause. -/
theorem tentativa_30_3a_redundante : tentativaGeral Crime.c30n3a.frame = true := by decide

/-- The attempt is punishable for art. 31 (4 years) and 28 n.º 3 by the general rule; not for 32 and 34-A. -/
theorem tentativa_sem_clausula :
    Crime.c31.tentativaPunivel = true ∧ Crime.c28n3.tentativaPunivel = true ∧
    Crime.c30n3b.tentativaPunivel = false ∧ Crime.c32n1.tentativaPunivel = false ∧ Crime.c32n2.tentativaPunivel = false ∧
    Crime.c34An1.tentativaPunivel = false ∧ Crime.c34An3a.tentativaPunivel = false ∧
    Crime.c34An3b.tentativaPunivel = false := by decide

/-! ## Art. 35 — accessory penalty -/

/-- Crimes by article, for the accessory penalty. -/
inductive TipoCrime | a27 | a28 | a28A | a29 | a30 | a31 | a32 | a33 | a34A | outro
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 35 n.º 1 (vigor 2023-09-09). Whoever is punished under 29 to 33 is sentenced to the ban from sports venues. -/
def condenadoNaInterdicao (t : TipoCrime) : Bool :=
  t == .a29 || t == .a30 || t == .a31 || t == .a32 || t == .a33

/-- Source: Lei 39/2009 [corpo] art. 35 n.º 9 (vigor 2023-09-09). The article also applies to another crime committed in a sports venue or in another context related to the sporting phenomenon. -/
def art35Aplicavel (t : TipoCrime) (emRecintoOuContextoDesportivo : Bool) : Bool :=
  condenadoNaInterdicao t || emRecintoOuContextoDesportivo

/-- Source: Lei 39/2009 [corpo] art. 35 n.º 1 (vigor 2023-09-09). The ban lasts 1 to 5 years (in months). -/
def duracaoInterdicaoValida (meses : Nat) : Bool := decide (12 ≤ meses) && decide (meses ≤ 60)

/-- Source: Lei 39/2009 [corpo] art. 35 n.ºs 3, 5 (vigor 2023-09-09). The duty to report to an authority may be included; it must be in case of recidivism in the crimes of 29 to 33. -/
def incluiApresentacao (reincidenteNosCrimes29a33 decidiuIncluir : Bool) : Bool :=
  reincidenteNosCrimes29a33 || decidiuIncluir

/-- A day of the period of the ban. -/
inductive Dia | livre | licenca | privado
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 35 n.ºs 6, 7 (vigor 2023-09-09). Days that count for the period: not those deprived of liberty by procedural measure, sentence or security measure,
but days on leave count because the ban remains in force then. -/
def diasContados (ds : List Dia) : Nat := (ds.filter (· != Dia.privado)).length

/-- Source: Lei 39/2009 [corpo] art. 35 n.ºs 6, 7 (vigor 2023-09-09). The ban has been served once the counted days reach its length (in days). -/
def interdicaoCumprida (ds : List Dia) (duracaoDias : Nat) : Bool := decide (duracaoDias ≤ diasContados ds)

/-- Deprivation of liberty extends the real end date: counted days never exceed elapsed days, and are
equal iff there is no deprived day. -/
theorem contados_le (ds : List Dia) : diasContados ds ≤ ds.length := by
  unfold diasContados
  exact List.length_filter_le _ _

theorem contados_eq_iff (ds : List Dia) : diasContados ds = ds.length ↔ Dia.privado ∉ ds := by
  unfold diasContados
  rw [List.length_filter_eq_length_iff]
  simp only [bne_iff_ne, ne_eq]
  constructor
  · intro h hp
    exact h _ hp rfl
  · intro h a ha hh
    subst hh
    exact h ha

/-- Source: Lei 39/2009 [corpo] art. 35 n.º 8 (vigor 2023-09-09). The application is reported to the PNID when indispensable (an input, not decided here). -/
def comunicaAoPNID (imprescindivel : Bool) : Bool := imprescindivel

/-! ## Art. 36 — interim measure -/

/-- Source: Lei 39/2009 [corpo] art. 36 n.º 1 (vigor 2023-09-09). The judge may impose the measures where there are strong indications of a crime of this Lei, or of any crime in a
sports venue or related context. -/
def podeImporMedida (fortesIndicios crimeDestaLei crimeEmContexto : Bool) : Bool :=
  fortesIndicios && (crimeDestaLei || crimeEmContexto)

/-- Source: Lei 39/2009 [corpo] art. 36 n.º 1 b) (vigor 2023-09-09). Forbidden to approach any venue during the 30 days before a spectacle and on its day (day numbers). -/
def proibidoAproximar (hoje espetaculo : Nat) : Bool := decide (espetaculo ≤ hoje + 30) && decide (hoje ≤ espetaculo)

/-- If spectacles are never more than 31 days apart, the ban of 36 n.º 1 b) covers every day. -/
theorem proibicao_36_continua (espetaculos : List Nat) (hoje : Nat)
    (h : ∃ e ∈ espetaculos, hoje ≤ e ∧ e ≤ hoje + 30) :
    ∃ e ∈ espetaculos, proibidoAproximar hoje e = true := by
  obtain ⟨e, he, h1, h2⟩ := h
  exact ⟨e, he, by simp [proibidoAproximar]; omega⟩

/-- Source: Lei 39/2009 [corpo] art. 36 n.º 2 (vigor 2023-09-09). Measure (a) lasts at most as long as the maximum of preventive detention (parameter, in days). -/
def duracaoMedidaAdmissivel (prazoMaxPrisaoPreventiva duracao : Nat) : Bool := decide (duracao ≤ prazoMaxPrisaoPreventiva)

/-- Source: Lei 39/2009 [corpo] art. 36 n.º 3 (vigor 2023-09-09). The measures may be combined with the duty to report to an authority. -/
def apresentacaoCumulavel (medidaDoN1 : Bool) : Bool := medidaDoN1


/-! ## Art. 40 — coimas -/

/-- The three articles whose acts art. 40 grades. -/
inductive Diploma | a39 | a39A | a39B
  deriving DecidableEq, Repr

/-- An act of art. 39, 39-A or 39-B: the number, and the alínea (`'-'` for the whole number). For art. 39-A
n.ºs 3 and 4 the alínea is the one of n.º 1 to which art. 40 refers them. -/
structure Ato where
  d : Diploma
  n : Nat
  al : Char
  deriving DecidableEq, Repr

/-- Acts of a number of an article, by alíneas. -/
def atos (d : Diploma) (n : Nat) (ls : List Char) : List Ato := ls.map fun c => ⟨d, n, c⟩

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 1 (vigor 2023-09-09). Acts of the first tier. -/
def tier1 : List Ato := atos .a39 1 ['c', 'm']

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 2 (vigor 2023-09-09). Acts of the second tier. -/
def tier2 : List Ato := atos .a39 1 ['a', 'b', 'e', 'f', 'k']

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 3 (vigor 2023-09-09). Acts of the third tier. -/
def tier3 : List Ato := atos .a39 1 ['g', 'h', 'i', 'j', 'l', 'n', 'o']

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 4 (vigor 2023-09-09). Acts of the fourth tier. -/
def tier4 : List Ato := atos .a39 1 ['d'] ++ atos .a39A 1 ['v', 'w', 'x'] ++ atos .a39A 2 ['e', 'f']

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 5 (vigor 2023-09-09). Acts of the fifth tier, with "os n.os 3 e 4 por referência às alíneas h), i) e k) do n.º 1". -/
def tier5 : List Ato :=
  atos .a39A 1 ['f', 'i', 'k'] ++ atos .a39A 2 ['c'] ++ atos .a39A 3 ['h', 'i', 'k'] ++ atos .a39A 4 ['h', 'i', 'k'] ++
    atos .a39B 2 ['e']

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 6 (vigor 2023-09-09). Acts of the sixth tier. -/
def tier6 : List Ato :=
  atos .a39A 1 ['a', 'b', 'c', 'd', 'e', 'g', 'h', 'j', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't'] ++
    atos .a39A 2 ['a', 'b', 'd'] ++ atos .a39A 4 ['j'] ++ atos .a39B 1 ['a', 'b', 'c', 'e', 'f', 'g'] ++
    atos .a39B 2 ['b', 'c'] ++ atos .a39B 3 ['-']

/-- The six tiers, by the number of art. 40 that states them. -/
def tabela : List (Nat × List Ato) := [(1, tier1), (2, tier2), (3, tier3), (4, tier4), (5, tier5), (6, tier6)]

/-- The number of art. 40 whose frame an act has. -/
def escalaoDe (a : Ato) : Option Nat := (tabela.find? fun p => p.2.contains a).map (·.1)

/-- A frame of coima in cents, limits divided by `den` (rational, so that the factors of the modifiers are exact). -/
structure Moldura where
  lo : Nat
  hi : Nat
  den : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 40 n.ºs 1 a 6 (vigor 2023-09-09). The frames: 250–3 740 €, 750–5 000 €, 1 000–10 000 €, 1 750–50 000 €, 3 000–100 000 €, 6 000–200 000 €. -/
def moldura : Nat → Option Moldura
  | 1 => some ⟨25000, 374000, 1⟩
  | 2 => some ⟨75000, 500000, 1⟩
  | 3 => some ⟨100000, 1000000, 1⟩
  | 4 => some ⟨175000, 5000000, 1⟩
  | 5 => some ⟨300000, 10000000, 1⟩
  | 6 => some ⟨600000, 20000000, 1⟩
  | _ => none

/-- Both limits grow from tier to tier. -/
theorem escaloes_crescem :
    ([1, 2, 3, 4, 5, 6].filterMap moldura).Pairwise (fun a b => a.lo < b.lo ∧ a.hi < b.hi) := by decide

/-- No act is in two tiers. -/
theorem tabela_sem_repetidos : (tabela.flatMap (·.2)).Nodup := by decide +kernel

/-- Every alínea a)–o) of art. 39 n.º 1 is graded. -/
theorem art39_graduado :
    ∀ c ∈ ['a','b','c','d','e','f','g','h','i','j','k','l','m','n','o'], (escalaoDe ⟨.a39, 1, c⟩).isSome = true := by
  decide +kernel

/-- Every act of art. 39-A and 39-B that is in force (39-A n.º 1 u), 39-B n.º 1 d), n.º 2 a), d), f) are revoked)
has a frame, with the owner's act of 39-A n.º 3 the only exception: see `n5_remete_n3_vazio`. -/
theorem art39A_39B_graduados :
    (∀ c ∈ ['a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q','r','s','t','v','w','x'],
        (escalaoDe ⟨.a39A, 1, c⟩).isSome = true) ∧
    (∀ c ∈ ['a','b','c','d','e','f'], (escalaoDe ⟨.a39A, 2, c⟩).isSome = true) ∧
    (∀ c ∈ ['h','i','j','k'], (escalaoDe ⟨.a39A, 4, c⟩).isSome = true) ∧
    (∀ c ∈ ['a','b','c','e','f','g'], (escalaoDe ⟨.a39B, 1, c⟩).isSome = true) ∧
    (∀ c ∈ ['b','c','e'], (escalaoDe ⟨.a39B, 2, c⟩).isSome = true) ∧
    (escalaoDe ⟨.a39B, 3, '-'⟩).isSome = true := by
  decide +kernel

/-- Art. 39-A n.º 3 punishes the owner for "o previsto na alínea d) do n.º 1": it refers to alínea d) only. -/
def a39A_n3_remete : Char := 'd'

/-- Finding that depends on the reading. Art. 40 n.º 5 grades «os n.os 3 e 4 por referência às
alíneas h), i) e k)», yet n.º 3 refers only to d): if the reference qualifies both numbers, the h),
i), k) entries for n.º 3 match no act, and the act of n.º 3 itself has no entry. No defect if it
qualifies only n.º 4. -/
theorem n5_remete_n3_vazio :
    (∀ c ∈ ['h', 'i', 'k'], escalaoDe ⟨.a39A, 3, c⟩ = some 5 ∧ c ≠ a39A_n3_remete) ∧
    escalaoDe ⟨.a39A, 3, a39A_n3_remete⟩ = none := by decide +kernel

/-- With the reference applied to both numbers, two readings for the owner of the recinto: literally
no frame; or the frame of the act of alínea d) (n.º 6, 6 000–200 000 €). If the reference qualifies
only n.º 4, the frame is that of n.º 5 (3 000–100 000 €). -/
theorem proprietario_leituras :
    escalaoDe ⟨.a39A, 3, a39A_n3_remete⟩ = none ∧ escalaoDe ⟨.a39A, 1, a39A_n3_remete⟩ = some 6 := by
  decide +kernel

/-- The circumstances that change the frame. -/
structure Circ where
  agenteDesportivo : Bool
  contraPessoaComDeficiencia : Bool
  /-- a more serious sanction applies under another provision -/
  sancaoMaisGraveAplicavel : Bool
  tentativa : Bool
  negligencia : Bool
  reincidente : Bool

/-- Product of fractions. -/
def mulF (x y : Nat × Nat) : Nat × Nat := (x.1 * y.1, x.2 * y.2)

/-- Alíneas of art. 39 n.º 1 raised by half when against people with disabilities. -/
def alineas40_8 : List Char := ['d', 'f', 'g', 'h', 'i', 'o']

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 7 (vigor 2023-09-09). Sports agents who practise or incite the acts of art. 39 n.º 1 pay double, in both limits. -/
def fator7 (a : Ato) (c : Circ) : Nat × Nat :=
  if c.agenteDesportivo && a.d == .a39 && a.n == 1 then (2, 1) else (1, 1)

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 8 (vigor 2023-09-09). Acts d), f), g), h), i), o) of art. 39 n.º 1 against people with disabilities: both limits raised by half, if no
more serious sanction is applicable. -/
def fator8 (a : Ato) (c : Circ) : Nat × Nat :=
  if c.contraPessoaComDeficiencia && !c.sancaoMaisGraveAplicavel && a.d == .a39 && a.n == 1 && alineas40_8.contains a.al
  then (3, 2) else (1, 1)

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 9 (vigor 2023-09-09). The attempt is punishable, both limits reduced by a third. -/
def fator9 (c : Circ) : Nat × Nat := if c.tentativa then (2, 3) else (1, 1)

/-- Source: Lei 39/2009 [corpo] art. 40 n.º 10 (vigor 2023-09-09). Negligence is punishable, both limits reduced to half. -/
def fator10 (c : Circ) : Nat × Nat := if c.negligencia then (1, 2) else (1, 1)

/-- Source: Lei 39/2009 [corpo] art. 41-A n.º 2 (vigor 2023-09-09). In case of recidivism both limits are raised by a third. -/
def fator41A (c : Circ) : Nat × Nat := if c.reincidente then (4, 3) else (1, 1)

/-- All modifiers, each applied to the limits as already modified (factors multiply). -/
def fator (a : Ato) (c : Circ) : Nat × Nat :=
  mulF (mulF (mulF (mulF (fator7 a c) (fator8 a c)) (fator9 c)) (fator10 c)) (fator41A c)

/-- Scale a frame by a fraction. -/
def Moldura.escala (m : Moldura) (f : Nat × Nat) : Moldura := ⟨m.lo * f.1, m.hi * f.1, m.den * f.2⟩

/-- Lower limit in cents (rounded down). -/
def Moldura.minCents (m : Moldura) : Nat := m.lo / m.den

/-- Source: Lei 39/2009 [corpo] art. 40 n.ºs 1 a 10 (vigor 2023-09-09). The frame of an act with its circumstances. -/
def coima40 (a : Ato) (c : Circ) : Option Moldura :=
  ((escalaoDe a).bind moldura).map (·.escala (fator a c))

/-- No circumstance. -/
def semCirc : Circ := ⟨false, false, false, false, false, false⟩

/-- Literal factors for an act of d) in the 4th tier by an agent against a person with disabilities: ×2 then
×1,5, i.e. ×3. -/
theorem n7_n8_multiplicado :
    (coima40 ⟨.a39, 1, 'd'⟩ { semCirc with agenteDesportivo := true, contraPessoaComDeficiencia := true }).map
      (fun m => m.minCents) = some 525000 := by decide

/-- If n.º 8 adds half of the original frame to the doubled one instead (×2,5), the minimum is 4 375 €, not 5 250 €. -/
theorem n7_n8_leituras :
    ((escalaoDe ⟨.a39, 1, 'd'⟩).bind moldura).map (fun m => (m.escala (5, 2)).minCents) = some 437500 ∧
    (coima40 ⟨.a39, 1, 'd'⟩ { semCirc with agenteDesportivo := true, contraPessoaComDeficiencia := true }).map
      (fun m => m.minCents) ≠ some 437500 := by decide

/-- Attempt and recidivism together: ×2/3 × 4/3 = ×8/9 (not ×1, as if the two thirds cancelled). -/
theorem tentativa_e_reincidencia (a : Ato) :
    fator a { semCirc with tentativa := true, reincidente := true } = (8, 9) := by
  simp [fator, fator7, fator8, fator9, fator10, fator41A, semCirc, mulF]

/-- Source: Lei 39/2009 [corpo] art. 41-A n.º 1 (vigor 2023-09-09). Recidivism: a new misdemeanour within two years after a conviction for another, if the agent is to be
blamed because the earlier sanction was not enough of a warning (an input). The two years end as in CC 279 c). -/
def reincidente41A (condenacao pratica : Date) (censuravel : Bool) : Bool :=
  decide (condenacao < pratica) && decide (pratica ≤ addMonths condenacao 24) && censuravel

/-- Two years from 29 February 2024 end on 28 February 2026. -/
theorem reincidente_29_fev :
    addMonths ⟨2024, 2, 29⟩ 24 = ⟨2026, 2, 28⟩ ∧
    reincidente41A ⟨2024, 2, 29⟩ ⟨2026, 2, 28⟩ true = true ∧
    reincidente41A ⟨2024, 2, 29⟩ ⟨2026, 3, 1⟩ true = false := by decide

/-- Source: Lei 39/2009 [corpo] art. 41-A n.º 3 (vigor 2023-09-09). For recidivism in promoter duties, closed doors for as long as the situation lasts, up to one season (spectacles). -/
def maxPortasFechadas41A3 (espetaculosAteSanarSituacao espetaculosDaEpoca : Nat) : Nat :=
  min espetaculosAteSanarSituacao espetaculosDaEpoca

/-- Source: Lei 39/2009 [corpo] art. 42 n.º 3 (vigor 2023-09-09). Closed doors or ban of the special zones, up to 12 spectacles. -/
def maxEspetaculos42_3 : Nat := 12

/-- The two ceilings for closed doors differ as soon as a season has more than 12 spectacles. -/
theorem portas_fechadas_tetos (epoca : Nat) (h : maxEspetaculos42_3 < epoca) :
    maxEspetaculos42_3 < maxPortasFechadas41A3 epoca epoca := by
  simp [maxPortasFechadas41A3, maxEspetaculos42_3] at *
  omega

/-! ## Art. 42 — accessory sanctions -/

/-- Source: Lei 39/2009 [corpo] art. 42 n.º 1 (vigor 2023-09-09). Acts of art. 39 n.º 1 that may carry the ban from venues. -/
def alineas42_1 : List Char := ['d', 'g', 'h', 'i', 'l', 'n', 'o']

/-- Source: Lei 39/2009 [corpo] art. 42 n.º 1 (vigor 2023-09-09). Ban of up to 3 years (36 months) for those acts, according to gravity and blame. -/
def maxInterdicaoMeses42_1 (a : Ato) : Option Nat :=
  if a.d == .a39 && a.n == 1 && alineas42_1.contains a.al then some 36 else none

/-- Source: Lei 39/2009 [corpo] art. 42 n.º 3 (vigor 2023-09-09). Acts of 39-A and 39-B may carry closed doors or the ban of the special zones, up to 12 spectacles. -/
def sancaoAcessoria42_3 (a : Ato) : Bool := a.d == .a39A || a.d == .a39B

/-- Source: Lei 39/2009 [corpo] art. 42 n.º 4 (vigor 2023-09-09). The sanction of n.º 3 is imposed on recidivism within two years of the acts 39-A n.º 1 n) to q) and any act of 39-B, or of
the promoter's duty on pyrotechnics. -/
def obrigatoria42_4 (a : Ato) (reincidenteEmDoisAnos violouDeverPirotecnia : Bool) : Bool :=
  reincidenteEmDoisAnos &&
    (((a.d == .a39A && a.n == 1 && ['n', 'o', 'p', 'q'].contains a.al) || a.d == .a39B) || violouDeverPirotecnia)

/-- Source: Lei 39/2009 [corpo] art. 42 n.º 5 (vigor 2023-09-09). Not complying with the sanctions of n.ºs 1 and 2 is qualified disobedience (a crime). -/
def desobedienciaQualificada42 (incumpriuSancao : Bool) : Bool := incumpriuSancao

/-! ## Art. 43 — procedure -/

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 3 (vigor 2023-09-09). The instruction takes 180 days, extendable once by the same period: the last day (day numbers). -/
def fimInstrucao (inicio : Nat) (prorrogada : Bool) : Nat := inicio + (if prorrogada then 180 + 180 else 180)

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 8 (vigor 2023-09-09). The security forces send the reports within five working days of the facts (first day excluded). -/
def prazoRemessaAutos (C : Cal) (ocorrencia : Nat) : Nat := addC C.biz ocorrencia 5

/-- Five working days are at least five days. -/
theorem remessa_ge_cinco (C : Cal) (o : Nat) : o + 5 ≤ prazoRemessaAutos C o := addC_ge C.biz o 5

/-- Facts on Friday 11 December 2026 are to be reported by Friday 18 December. -/
theorem remessa_exemplo :
    prazoRemessaAutos pt (Date.toDays ⟨2026, 12, 11⟩) = Date.toDays ⟨2026, 12, 18⟩ := by decide +kernel

/-- Alíneas of 39 n.º 1 for which the interim ban of 43 n.º 9 exists. -/
def alineas43_9 : List Char := ['d', 'g', 'h', 'i', 'n', 'o']

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 9 (vigor 2023-09-09). The APCVD president may, on the instructor's proposal and with strong indications of acts d), g), h), i), n), o)
of 39 n.º 1, impose the interim ban from venues until the decision. -/
def podeMedidaCautelar43_9 (a : Ato) (fortesIndicios propostaDoInstrutor : Bool) : Bool :=
  fortesIndicios && propostaDoInstrutor && a.d == .a39 && a.n == 1 && alineas43_9.contains a.al

/-- The interim ban of 43 n.º 9 covers the acts of 42 n.º 1 except l). -/
theorem cautelar_43_9_vs_42_1 :
    (∀ c ∈ alineas43_9, c ∈ alineas42_1) ∧ alineas42_1.filter (· ∉ alineas43_9) = ['l'] := by decide

/-- Who gives the binding opinion. -/
inductive Parecer | cicdr | cig
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 10 (vigor 2023-09-09). Indications of discrimination by racial or ethnic origin, colour, nationality, ancestry or territory (a): opinion of the CICDR; by sex,
sexual orientation or gender identity (b): of the CIG. Requested within 5 days. -/
def parecerDe (origemRacial : Bool) : Parecer := if origemRacial then .cicdr else .cig

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 10 (vigor 2023-09-09). The request is made within five days. -/
def pedidoParecerNoPrazo (diasDesdeIndicios : Nat) : Bool := decide (diasDesdeIndicios ≤ 5)

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 11 (vigor 2023-09-09). The opinions are issued within 20 days, after which the final decision may be given (read: once the opinion is in, or
more than 20 days after the request). -/
def podeDecisaoFinal (haIndiciosDiscriminacao parecerEmitido : Bool) (diasDesdePedido : Nat) : Bool :=
  !haIndiciosDiscriminacao || parecerEmitido || decide (20 < diasDesdePedido)

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 12 (vigor 2023-09-09). The APCVD may order the interim ban from venues if there are strong indications of a crime in the context of a spectacle or related event. -/
def podeCautelarPorCrime (fortesIndicios crimeNoContexto : Bool) : Bool := fortesIndicios && crimeNoContexto

/-- Source: Lei 39/2009 [corpo] art. 43 n.º 13 (vigor 2023-09-09). The measure ends as soon as the inquiry is opened or, in any case, ten days after it was determined (day numbers). -/
def fimCautelar (determinada : Nat) (abertura : Option Nat) : Nat :=
  match abertura with
  | none => determinada + 10
  | some i => min i (determinada + 10)

/-- The measure never lasts more than ten days. -/
theorem cautelar_ate_10 (d : Nat) (i : Option Nat) : fimCautelar d i ≤ d + 10 := by
  cases i <;> simp [fimCautelar]
  exact Nat.min_le_right _ _

/-! ## Art. 43-A — summary procedure -/

/-- Source: Lei 39/2009 [corpo] art. 43-A n.º 1 (vigor 2023-09-09). The coima cap: at most two thirds of the minimum of the abstract frame (`c ≤ 2/3 · lo/den`). -/
def coimaNoTeto (m : Moldura) (c : Nat) : Bool := decide (3 * (c * m.den) ≤ 2 * m.lo)

/-- Source: Lei 39/2009 [corpo] art. 43-A n.º 1 (vigor 2023-09-09). Summary decision: report with simple and evident proof, within 20 days, before the formal accusation, a warning or a
coima within the cap. -/
def sumarissimoAdmissivel (provaSimplesEEvidente : Bool) (diasDesdeAuto : Nat) (jaAcusou : Bool)
    (m : Moldura) (admoestacao : Bool) (coima : Nat) : Bool :=
  provaSimplesEEvidente && decide (diasDesdeAuto ≤ 20) && !jaAcusou && (admoestacao || coimaNoTeto m coima)

/-- A coima under the summary procedure is always below the minimum of the frame. -/
theorem sumarissimo_abaixo_do_minimo (m : Moldura) (c : Nat) (h0 : 0 < m.lo) (h : coimaNoTeto m c = true) :
    c * m.den < m.lo := by
  simp only [coimaNoTeto, decide_eq_true_eq] at h
  omega

/-- "A moldura abstratamente prevista": the frame of the tier or the frame with the circumstances. For a
negligent act of 39 n.º 1 c) (tier 1) a coima of 160 € is within the cap of the tier and not of the halved frame. -/
theorem sumarissimo_leituras :
    (((escalaoDe ⟨.a39, 1, 'c'⟩).bind moldura).map (fun m => coimaNoTeto m 16000)) = some true ∧
    ((coima40 ⟨.a39, 1, 'c'⟩ { semCirc with negligencia := true }).map (fun m => coimaNoTeto m 16000)) = some false := by
  decide

/-- Source: Lei 39/2009 [corpo] art. 43-A n.º 2 (vigor 2023-09-09). The APCVD may also fix a deadline for the legal behaviour. -/
def comportamentoFixado (fixouPrazo : Bool) : Bool := fixouPrazo

/-- Source: Lei 39/2009 [corpo] art. 43-A n.º 4 (vigor 2023-09-09). The decision is written, names the arguido, briefly describes the facts, the provisions violated, and ends with the
warning or the coima applied. -/
def decisaoSumarissimaValida (escrita identificaArguido descreveFactos indicaNormas terminaComSancao : Bool) : Bool :=
  escrita && identificaArguido && descreveFactos && indicaNormas && terminaComSancao

/-- A day (counted from the notification) falls within a number of days. -/
def noPrazo (d : Option Nat) (n : Nat) : Bool :=
  match d with
  | some x => decide (x ≤ n)
  | none => false

/-- Source: Lei 39/2009 [corpo] art. 43-A n.ºs 5, 6 (vigor 2023-09-09). The proceedings go on, and the summary decision lapses, if the arguido refuses within 5 days, asks for further inquiry, does not do what
n.º 2 required, or does not pay within 10 days. `literal`: also if he is silent in the 5 days, i.e. has neither refused nor paid by then. -/
def prossegue43A (literal : Bool) (recusouNoDia pagouNoDia : Option Nat) (pediuDiligencia cumpriuN2 : Bool) : Bool :=
  noPrazo recusouNoDia 5 || pediuDiligencia || !cumpriuN2 || !noPrazo pagouNoDia 10 ||
    (literal && !noPrazo pagouNoDia 5)

/-- Source: Lei 39/2009 [corpo] art. 43-A n.º 7 (vigor 2023-09-09). Compliance and payment make the decision final (it is then communicated to the organizer). -/
def decisaoDefinitiva43A (literal : Bool) (recusouNoDia pagouNoDia : Option Nat) (pediuDiligencia cumpriuN2 : Bool) : Bool :=
  !prossegue43A literal recusouNoDia pagouNoDia pediuDiligencia cumpriuN2

/-- Source: Lei 39/2009 [corpo] art. 43-A n.º 8 (vigor 2023-09-09). A decision so given cannot be appealed. -/
def podeRecorrer43A (decisaoDefinitiva : Bool) : Bool := !decisaoDefinitiva

/-- Finding that depends on the reading: if silence by day 5 ends the decision by itself, paying on
any of days 6 to 10, without refusing, comes too late. No defect if the payment within the 10 days
counts as acceptance: the decision is then final. -/
theorem pagar_depois_do_quinto_dia (d : Nat) (h1 : 6 ≤ d) (h2 : d ≤ 10) :
    decisaoDefinitiva43A true none (some d) false true = false ∧
    decisaoDefinitiva43A false none (some d) false true = true := by
  simp [decisaoDefinitiva43A, prossegue43A, noPrazo]
  omega

/-- By the literal reading the days to pay that keep the decision are days 0 to 5, not 0 to 10. -/
theorem sumarissimo_leituras_dias (d : Nat) :
    (decisaoDefinitiva43A true none (some d) false true = true ↔ d ≤ 5) ∧
    (decisaoDefinitiva43A false none (some d) false true = true ↔ d ≤ 10) := by
  simp [decisaoDefinitiva43A, prossegue43A, noPrazo]
  omega

/-! ## Art. 44 — proceeds -/

/-- Shares in hundredths of a cent (percent × total). -/
structure Reparticao where
  estado : Nat
  regiaoAutonoma : Nat
  apcvd : Nat
  policiamento : Nat
  forcaSeguranca : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 44 n.ºs 1, 2 (vigor 2019-09-12). 60 % to the State (to the Autonomous Region if the offence was committed there), 20 % to the APCVD, 10 % to policing costs, 10 % to the
security force that drew up the report. -/
def reparte44 (naRegiao : Bool) (total : Nat) : Reparticao :=
  { estado := if naRegiao then 0 else 60 * total, regiaoAutonoma := if naRegiao then 60 * total else 0,
    apcvd := 20 * total, policiamento := 10 * total, forcaSeguranca := 10 * total }

/-- The four shares exhaust the coima. -/
theorem reparte44_soma (r : Bool) (t : Nat) :
    let x := reparte44 r t
    x.estado + x.regiaoAutonoma + x.apcvd + x.policiamento + x.forcaSeguranca = 100 * t := by
  cases r <;> simp [reparte44] <;> omega

/-! ## Art. 46 — disciplinary sanctions -/

/-- Sanctions of n.º 1, by alínea. -/
inductive Sancao | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Infractions of n.ºs 2, 3, 4 and 6. -/
inductive Infr | i2a | i2b | i2c | i3a | i3b | i3c | i3d | i4a | i4b | i4c | i6
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 46 n.ºs 2, 3, 4, 6 (vigor 2023-09-09). The sanction of n.º 1 each infraction carries: 2 → closing the venue, loss of results or points (a); 3 → closed doors (b);
4 → fine (c); 6 → ban from the activity and from venues (d, e). -/
def sancoesDe : Infr → List Sancao
  | .i2a | .i2b | .i2c => [.a]
  | .i3a | .i3b | .i3c | .i3d => [.b]
  | .i4a | .i4b | .i4c => [.c]
  | .i6 => [.d, .e]

/-- Source: Lei 39/2009 [corpo] art. 46 n.º 3 b) (vigor 2023-09-09). Disturbances or invasion that unjustifiably delay the start or restart or interrupt it, not definitively. -/
def descr3b (disturbios invasao atrasoOuInterrupcaoInjustificada : Bool) : Bool :=
  (disturbios || invasao) && atrasoOuInterrupcaoInjustificada

/-- Source: Lei 39/2009 [corpo] art. 46 n.º 4 c) (vigor 2023-09-09). Disturbances that unjustifiably delay the start or restart or interrupt it, not definitively. -/
def descr4c (disturbios atrasoOuInterrupcaoInjustificada : Bool) : Bool := disturbios && atrasoOuInterrupcaoInjustificada

/-- Every case of 4 c) is a case of 3 b): the fine is on top of closed doors ("sem prejuízo"). -/
theorem descr4c_implica_3b : ∀ d i a : Bool, descr4c d a = true → descr3b d i a = true := by decide

/-- Source: Lei 39/2009 [corpo] art. 46 n.º 5 (vigor 2023-09-09). If the facts of n.º 4 damage the facilities so that safety is at stake, the venue stays closed until repaired. -/
def recintoInterdito (danosComprometemSeguranca reposto : Bool) : Bool := danosComprometemSeguranca && !reposto

/-- Source: Lei 39/2009 [corpo] art. 46 n.º 6 (vigor 2023-09-09). Ban from the activity and from venues of officials who practise or incite violence, racism, xenophobia, intolerance: not less than 60 days (no
maximum is stated). -/
def duracaoDirigentesValida (dias : Nat) : Bool := decide (60 ≤ dias)

/-- Source: Lei 39/2009 [corpo] art. 46 n.º 7 (vigor 2023-09-09). Recidivism in the same season of the infractions of n.ºs 2 to 4 is obligatorily punished with a) or b) of n.º 1. -/
def cumpreReincidencia46 (reincideNaMesmaEpoca : Bool) (aplicadas : List Sancao) : Bool :=
  !reincideNaMesmaEpoca || aplicadas.contains .a || aplicadas.contains .b

/-- A reincident n.º 4 infraction cannot be punished by the fine alone. -/
theorem reincidencia_46_sem_so_multa : cumpreReincidencia46 true [.c] = false := by decide

/-! ## Art. 50 and 53 — transitional deadlines and entry into force -/

/-- Source: Lei 39/2009 [corpo] art. 50 n.º 1 (vigor 2023-09-09). By the start of the 2009–2010 season (a parameter): the organizer's regulations, the supporters group's compliance, and the
installation of the video surveillance by the promoter. -/
def cumpriuAteInicioEpoca (feito inicioEpoca0910 : Date) : Bool := decide (feito ≤ inicioEpoca0910)

/-- Source: Lei 39/2009 [corpo] art. 50 n.º 2 (vigor 2023-09-09). A promoter that gains the right to take part in professional competitions has one year, from the start of the
season in which the right is obtained, to comply. -/
def prazoAdequacao (inicioEpoca : Date) : Date := addMonths inicioEpoca 12

/-- If "the season in which the right is obtained" is the one ending with the promotion, the deadline falls
on the start of the next season, when the club already plays in the new league; read as the first season
in the league it is one year later. -/
theorem prazo50_leituras (inicioEpocaDaSubida inicioEpocaSeguinte : Date)
    (h : inicioEpocaSeguinte = addMonths inicioEpocaDaSubida 12) :
    prazoAdequacao inicioEpocaDaSubida = inicioEpocaSeguinte ∧
    prazoAdequacao inicioEpocaSeguinte = addMonths inicioEpocaSeguinte 12 := by
  exact ⟨h.symm, rfl⟩

/-- Source: Lei 39/2009 [corpo] art. 53 (vigor 1900-01-01). The Lei enters into force 30 days after its publication (the day of publication excluded). -/
def entradaEmVigor (publicacao : Date) : Date := Date.addDays publicacao 30

/-- Published on 30 July 2009 (DR 146, Série I): in force on 29 August 2009. -/
theorem entrada_em_vigor_lei39 : entradaEmVigor ⟨2009, 7, 30⟩ = ⟨2009, 8, 29⟩ := by decide

end Law.Acts.Lei_39_2009.P002
