import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Trabalho.Contraordenacoes

/-!
# Lei 105/2009 (regulation of the Código do Trabalho): minors in cultural, artistic and advertising activities,
# training plan, working period, verification of sickness, workers with wages in arrears, social report,
# group time-bank referendum

## Articles formalized
`Lei 105/2009 [corpo]`: 2 (activities allowed to minors), 3 (duration and timing of the activity), 5 (authorisation or
communication), 6 (application for authorisation), 7 (decision of the CPCJ, tacit approval or refusal), 8 (communication
procedure), 10 (change of school timetable or results, revocation), 14 (training plan consultation), 16 (período de
laboração), 17, 18 and 20 (verification and re-assessment of sickness), 25 (unemployment benefits), 26, 27, 28 and 30
(suspension of executions when wages are in arrears), 32 (annual social report), 32-A and 32-B (group time-bank
referendum). Art. 1 (object) is triaged as reference-only.

## Modelling choices and readings
* Severity of a contra-ordenação is `Law.Trabalho.Contraordenacoes.Grav` (amounts in that module). The argument of each
  `coima…` function is the number of the paragraph infringed; `none` means that the article provides no coima for it.
* Ages are completed years. Art. 3 durations are in **minutes** (the pauses of n.º 5 are 30 minutes); clock times in
  hours of the day (0–24).
* Day-level periods use day numbers (e.g. `Date.toDays`), last day = trigger + n; hour-level periods ("48 horas",
  "vinte e quatro horas") use hour stamps. Business days ("dias úteis") are counted with a calendar predicate
  `util : Nat → Bool` given as a parameter (`diasUteis a b` = business days in (a, b]). A minimum
  notice in business days (6 n.º 2 d), 8 n.º 1, 32-B n.º 7) counts back from the act
  (`diasUteisAntes a b` = business days in [a, b)). Periods in months or years use
  `Law.Prazos.addMonths`. Plain "n dias" periods addressed to a public body (art. 7 n.º 4, art. 10 n.º 8) are taken as
  calendar days; the general counting rules of `Law.Prazos.Counting` are not applied here.
* Judgment is input: "risco para a segurança ou a saúde", "efeitos gravosos", "motivo atendível", "riscos graves",
  "relevante diminuição do aproveitamento", "adequada a corrigir", "imprescindíveis à economia doméstica", whether the
  documents are "favoráveis", etc.
* Art. 3 n.º 1 d)–e): "qualquer dos limites ser excedido até três horas" is read as: each daily limit may be exceeded
  by up to 3 h on a day without school activities, and the weekly limit by up to 3 h, the excess coming from such days.
* Art. 3 n.º 4 (school holidays) is read as the special rule for holiday weeks for ages 6–15; below 6, n.º 1 applies
  in holidays too. Comparing with n.º 1: for ages 7–11 the n.º 1 limits with the 3-hour excess (6 h / 12 h) are exactly
  the holiday limits; for 12–15 the holiday week allows 16 h against 15 h; at 6 the holiday day jumps from 2 h to 6 h
  (`ferias_vs_n1`). Notes, not findings.
* Art. 3 n.º 5: "metade do período diário" is the daily limit applicable that day (with the excess, if used).
* Art. 3 n.º 6: the extended window to 24 h is only for "espectáculos de natureza cultural ou artística", not advertising.
* Art. 3 n.º 7 has two readings, both encoded (`Leitura7`): restrictive (n.ºs 1–5 apply *only* to minors covered by
  compulsory schooling) and extensive (they apply also to them, otherwise by their own terms). See the finding.
* Art. 5 n.º 2: "decorra num período de vinte e quatro horas" = end − start ≤ 24 h; "nos 180 dias anteriores" = a
  previous participation on any of the 180 days before the start day disqualifies.
* Art. 7 n.º 5: "já não estiver abrangido pela escolaridade obrigatória" is an input (schooling ceased). Tacit approval
  on that branch does not look at the documents at all, so an unfavourable union/employers' opinion (the only document
  of 6 n.º 2 a)–d) whose content can be unfavourable, cf. 6 n.º 2 e)) does not prevent it (`tacito_ignora_documentos`).
  This is the statute's design, not a finding.
* Art. 17 n.º 4 a): "num dos três dias úteis seguintes" is counted from the day of the convocation.
* Art. 25 n.º 2: "um subsídio por cada três retribuições mensais não recebidas" is read with integer division, so fewer
  than three unpaid months give nothing for the arrears period (`mora_menos_de_tres_nada`).
* Art. 32-A n.º 3: "até cinco ou mais trabalhadores" = at most 3 members if the regime covers ≤ 5 workers, at most 5 if
  more than 5.
* Art. 16 n.º 7 punishes "violação do disposto nos n.os 1, 2 e 3": read as operating outside 7–20 h without a valid
  authorisation of n.º 2 or n.º 3 (`laboracaoPermitida`).
* Art. 20 n.º 2 cites "o médico referido no n.º 2 do artigo anterior" (art. 19, outside this batch): the designation
  is a Bool input.

## Findings
* `n7_restrito_sem_limites_abaixo_de_6`, `n1_tem_limite_abaixo_de_16`: art. 3 n.º 7 says «Os n.os 1 a 5 são aplicáveis
  a menor que esteja abrangido pela escolaridade obrigatória». Under Lei 85/2009 art. 2 n.º 1 (school age 6 to 18,
  defined locally) no child under 6 is covered, so on the restrictive reading no hour limit of n.º 1 applies under 6:
  n.º 1 a) (under 1 year, 1 h/week) and b) (1–2 years, 2 h/week) can never apply, nor c) for ages 3–5. The coima of
  n.º 8 then has nothing to bite on for the youngest children (n.º 6, the 8–20 h window, still applies). Depends on
  reading n.º 7 as restrictive and "abrangido" as defined by Lei 85/2009 art. 2; on the extensive reading the limits
  apply to everyone under 16 (`n7_extensivo_igual_n1`).

## Left out
* Art. 6 n.º 3 (who may give the opinion), art. 7 n.ºs 1, 7, 8, art. 10 n.ºs 1, 2, 4, 5, 7, art. 32 n.ºs 1, 2, 7,
  art. 32-B n.ºs 5–6: competence and content of communications, no decidable condition beyond what is encoded.
-/

namespace Law.Acts.Lei_105_2009.P007

open Law
open Law.Prazos (bizW dentroDeUteis)
open Law.Trabalho.Contraordenacoes (Grav)

/-- Business days in the interval (a, b], for a calendar predicate `util`. -/
def diasUteis (util : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => util (a + 1 + i))).length

/-- Business days in the interval [a, b): those of a minimum notice given on `a` for an act of `b`.

Source: DL 47344/1966 [anexo] art. 279 b) (vigor 1900-01-01), counted back. -/
def diasUteisAntes (util : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => util (a + i))).length

/-! ## Art. 2 — activities allowed to a minor -/

/-- A participation of a minor in a cultural, artistic or advertising activity. -/
structure Participacao2 where
  idade : Nat
  /-- contact with an animal, substance or dangerous activity that may be a risk to safety or health (judgment) -/
  contactoPerigoso : Bool
  /-- the spectacle involves animals -/
  envolveAnimais : Bool
  /-- the activity, including rehearsals, takes place under the watch of a parent, legal representative or adult sibling -/
  vigilanciaFamiliar : Bool

/-- Source: Lei 105/2009 [corpo] art. 2 n.ºs 1-3 (vigor 1900-01-01). Allowed iff no dangerous contact, and, if animals
are involved, the minor is at least 12 and watched by a parent, legal representative or adult sibling. -/
def permitida2 (p : Participacao2) : Bool :=
  !p.contactoPerigoso && (!p.envolveAnimais || (decide (12 ≤ p.idade) && p.vigilanciaFamiliar))

/-- Source: Lei 105/2009 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Violation of n.ºs 2 or 3: muito grave, imputed to the
promoter. -/
def coima2 : Nat → Option Grav
  | 2 => some .mg
  | 3 => some .mg
  | _ => none

inductive Acessoria
  | publicidade | interdicaoProfissao | privacaoSubsidio | encerramento
  deriving DecidableEq, Repr

/-- Source: Lei 105/2009 [corpo] art. 2 n.º 4 a)-c) (vigor 1900-01-01). Available accessory sanctions: publicity of the
conviction always; a)-c) only in view of the serious effects on the minor or the promoter's economic benefit. -/
def acessorias2 (efeitosGravosos beneficioEconomico : Bool) : List Acessoria :=
  .publicidade ::
    (if efeitosGravosos || beneficioEconomico then [.interdicaoProfissao, .privacaoSubsidio, .encerramento] else [])

/-! ## Art. 3 — duration and timing of the activity -/

/-- Limits in minutes: daily limit (if any), weekly limit, and the excess allowed on days without school activities. -/
structure Limites where
  diario : Option Nat
  semanal : Nat
  acrescimo : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 1 a)-e) (vigor 1900-01-01). Limits by age, including rehearsals: < 1 year
1 h/week; 1–2: 2 h/week; 3–6: 2 h/day, 4 h/week; 7–11: 3 h/day, 9 h/week; 12–15: 4 h/day, 12 h/week; for the last two
each limit may be exceeded by up to 3 h on days without school activities. None from 16. -/
def limites3 (idade : Nat) : Option Limites :=
  if idade < 1 then some ⟨none, 60, 0⟩
  else if idade < 3 then some ⟨none, 120, 0⟩
  else if idade < 7 then some ⟨some 120, 240, 0⟩
  else if idade < 12 then some ⟨some 180, 540, 180⟩
  else if idade < 16 then some ⟨some 240, 720, 180⟩
  else none

/-- One day of activity: minutes and whether the day has no school activities. -/
structure Dia where
  minutos : Nat
  semEscola : Bool

def somaMin (s : List Dia) : Nat := (s.map (·.minutos)).foldr (· + ·) 0
def somaSemEscola (s : List Dia) : Nat := ((s.filter (·.semEscola)).map (·.minutos)).foldr (· + ·) 0

/-- Daily limit applicable on day `d` (with the excess on a day without school). -/
def limiteDia (L : Limites) (d : Dia) : Option Nat :=
  L.diario.map (fun x => x + if d.semEscola then L.acrescimo else 0)

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 1 (vigor 1900-01-01). A school-term week respects the limits `L`: each day
within its (possibly extended) daily limit; the week within the weekly limit plus at most the excess, and only as far as
it was done on days without school activities. -/
def cumpreSemana (L : Limites) (semana : List Dia) : Bool :=
  semana.all (fun d => match limiteDia L d with | some x => decide (d.minutos ≤ x) | none => true) &&
  decide (somaMin semana ≤ L.semanal + min L.acrescimo (somaSemEscola semana))

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 4 a)-b) (vigor 1900-01-01). School holidays: 6–11, 6 h/day and 12 h/week;
12–15, 7 h/day and 16 h/week (minutes; no excess). -/
def limitesFerias (idade : Nat) : Option Limites :=
  if 6 ≤ idade ∧ idade < 12 then some ⟨some 360, 720, 0⟩
  else if 12 ≤ idade ∧ idade < 16 then some ⟨some 420, 960, 0⟩
  else none

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 4 (vigor 1900-01-01). The activity may take place in at most half of the
school-holiday period (days). -/
def metadeFerias (diasAtividade diasFerias : Nat) : Bool := decide (2 * diasAtividade ≤ diasFerias)

/-- Limits applicable to a week, in term time or in holidays (holiday rule as the special rule where it covers the age). -/
def limitesN1N4 (idade : Nat) (ferias : Bool) : Option Limites :=
  if ferias then (match limitesFerias idade with | some l => some l | none => limites3 idade) else limites3 idade

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 5 (vigor 1900-01-01). In cases c)-e) of n.º 1 or n.º 4: pauses of at least
30 minutes, so that no consecutive block exceeds half of the daily limit `limite` (minutes). -/
def pausasOk (limite : Nat) (blocos pausas : List Nat) : Bool :=
  blocos.all (fun b => decide (2 * b ≤ limite)) && pausas.all (fun p => decide (30 ≤ p)) &&
  decide (pausas.length + 1 ≥ blocos.length)

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 2 (vigor 1900-01-01). In term time: not during school hours, at least one
hour between the activity and classes, no prevention of school activities (inputs: overlap, gap in minutes). -/
def compativelAulas (coincideHorario : Bool) (intervaloMin : Nat) (impossibilitaEscolares : Bool) : Bool :=
  !coincideHorario && decide (60 ≤ intervaloMin) && !impossibilitaEscolares

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 3 (vigor 1900-01-01). At least one day a week without activity, coinciding
in term time with a rest day. -/
def descansoSemanal (diasSemAtividade : Nat) (coincideComDescanso periodoAulas : Bool) : Bool :=
  decide (1 ≤ diasSemAtividade) && (!periodoAulas || coincideComDescanso)

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Time window: 8–20 h; from age 7 and only for cultural
or artistic spectacles, 8–24 h (clock hours, start and end). -/
def janelaOk (idade inicio fim : Nat) (espetaculoCulturalArtistico : Bool) : Bool :=
  let limite := if 7 ≤ idade && espetaculoCulturalArtistico then 24 else 20
  decide (8 ≤ inicio) && decide (inicio ≤ fim) && decide (fim ≤ limite)

/-- Source: Lei 85/2009 [corpo] art. 2 n.º 1 (vigor 1900-01-01). School age for compulsory schooling: 6 to 18
(used to read art. 3 n.º 7 of Lei 105/2009; "abrangido" implies this age). -/
def idadeEscolar (idade : Nat) : Bool := decide (6 ≤ idade) && decide (idade ≤ 18)

inductive Leitura7 | restritiva | extensiva
  deriving DecidableEq, Repr

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 7 (vigor 1900-01-01). Scope of n.ºs 1–5: restrictive reading, only minors
covered by compulsory schooling; extensive reading, by their own terms (also those minors). Returns the n.º 1/4
limits that bind, if any. -/
def limitesAplicaveis (l : Leitura7) (abrangido : Bool) (idade : Nat) (ferias : Bool) : Option Limites :=
  match l with
  | .restritiva => if abrangido then limitesN1N4 idade ferias else none
  | .extensiva => limitesN1N4 idade ferias

/-- Source: Lei 105/2009 [corpo] art. 3 n.º 8 (vigor 1900-01-01). Any violation of the article: muito grave, imputed to
the promoter (accessory sanctions of art. 2 n.º 4 available). -/
def coima3 (n : Nat) : Option Grav := if 1 ≤ n ∧ n ≤ 7 then some .mg else none

/-- Finding (restrictive reading of n.º 7): no hour limit binds any child under 6, since such a child cannot be covered
by compulsory schooling (Lei 85/2009 art. 2 n.º 1). -/
theorem n7_restrito_sem_limites_abaixo_de_6 (idade : Nat) (abrangido ferias : Bool)
    (h85 : abrangido = true → idadeEscolar idade = true) (h : idade < 6) :
    limitesAplicaveis .restritiva abrangido idade ferias = none := by
  cases abrangido with
  | false => rfl
  | true =>
    have := h85 rfl
    simp [idadeEscolar] at this
    omega

/-- n.º 1 itself sets a limit for every age under 16 — including those the restrictive reading leaves out. -/
theorem n1_tem_limite_abaixo_de_16 (idade : Nat) (h : idade < 16) : (limites3 idade).isSome := by
  unfold limites3
  repeat (first | split | rfl | omega)

theorem n7_extensivo_igual_n1 (abrangido : Bool) (idade : Nat) :
    limitesAplicaveis .extensiva abrangido idade false = limites3 idade := rfl

/-- Comparison of the holiday limits (n.º 4) with the n.º 1 limits plus the 3-hour excess: equal for ages 7–11,
one weekly hour more in holidays for 12–15, and a jump from 2 h to 6 h a day at age 6. -/
theorem ferias_vs_n1 :
    (∀ i, 7 ≤ i → i < 12 → limitesFerias i = some ⟨some (180 + 180), 540 + 180, 0⟩ ∧
        limites3 i = some ⟨some 180, 540, 180⟩) ∧
    (∀ i, 12 ≤ i → i < 16 → limitesFerias i = some ⟨some (240 + 180), 720 + 180 + 60, 0⟩) ∧
    limites3 6 = some ⟨some 120, 240, 0⟩ ∧ limitesFerias 6 = some ⟨some 360, 720, 0⟩ := by
  refine ⟨fun i h1 h2 => ?_, fun i h1 h2 => ?_, rfl, rfl⟩
  · constructor
    · unfold limitesFerias; rw [if_pos (by omega)]
    · unfold limites3
      rw [if_neg (by omega), if_neg (by omega), if_neg (by omega), if_pos (by omega)]
  · unfold limitesFerias; rw [if_neg (by omega), if_pos (by omega)]

/-- Under 7, the activity can never extend past 20 h, whatever the spectacle. -/
theorem janela_abaixo_de_7 (idade inicio fim : Nat) (e : Bool) (h : idade < 7)
    (hj : janelaOk idade inicio fim e = true) : fim ≤ 20 := by
  have h7 : (7 ≤ idade) = False := by simp; omega
  simp [janelaOk, h7] at hj
  omega

/-! ## Art. 5 — authorisation or communication -/

inductive Regime5 | autorizacao | comunicacao
  deriving DecidableEq, Repr

/-- Source: Lei 105/2009 [corpo] art. 5 n.ºs 1-2 (vigor 1900-01-01). Communication suffices only if the participation
lies within 24 hours (hour stamps), the minor is at least 13, and did not take part in any art. 2 activity in the
180 days before the start day (day numbers); otherwise authorisation is required. -/
def regime5 (idade inicioH fimH diaInicio : Nat) (ultimaParticipacao : Option Nat) : Regime5 :=
  let semRecente := match ultimaParticipacao with
    | none => true
    | some u => decide (u + 180 < diaInicio)
  if decide (fimH ≤ inicioH + 24) && decide (13 ≤ idade) && semRecente then .comunicacao else .autorizacao

/-- Source: Lei 105/2009 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The authorisation lasts for the participation, at most
nine months from its grant; a longer participation requires renewal. Returns the end of validity. -/
def fimValidade5 (concessao fimParticipacao : Date) : Date :=
  let max9 := Law.Prazos.addMonths concessao 9
  if fimParticipacao ≤ max9 then fimParticipacao else max9

def precisaRenovacao5 (concessao fimParticipacao : Date) : Bool :=
  decide (Law.Prazos.addMonths concessao 9 < fimParticipacao)

/-- Source: Lei 105/2009 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Violation of n.ºs 1, 2 or 4: muito grave, imputed to
the promoter. -/
def coima5 : Nat → Option Grav
  | 1 => some .mg
  | 2 => some .mg
  | 4 => some .mg
  | _ => none

theorem comunicacao_exige_13 (idade a b d : Nat) (u : Option Nat)
    (h : regime5 idade a b d u = .comunicacao) : 13 ≤ idade := by
  unfold regime5 at h
  by_cases h13 : 13 ≤ idade
  · exact h13
  · simp [h13] at h

/-! ## Art. 6 — application for authorisation -/

/-- Contents of the written application (n.º 1 a)-g)) and its annexes (n.º 2 a)-e)). -/
structure Pedido6 where
  identificacaoENascimento : Bool
  estabelecimentoEnsino : Bool
  atividadeELocal : Bool
  sinopse : Bool
  duracao : Bool
  horasDiariasSemanais : Bool
  pessoaVigilancia : Bool
  fichaAptidao : Bool
  declaracaoHorarioEscolar : Bool
  autorizacaoRepresentantes : Bool
  /-- opinions of union and employers' association received -/
  pareceresRecebidos : Bool
  /-- day the opinion was requested, if no answer -/
  diaPedidoParecer : Option Nat
  /-- some opinion is unfavourable -/
  parecerDesfavoravel : Bool
  apreciacaoPromotora : Bool

/-- The application (or renewal) is complete: all elements of n.º 1 (b) and the school declaration
only for a minor in compulsory schooling); the opinions, or proof that they were requested at least
five business days before the application day, counted back («pelo menos cinco dias úteis antes da
apresentação do requerimento»); the promoter's comments if an opinion is unfavourable.

Source: Lei 105/2009 [corpo] art. 6 n.ºs 1-2, 4 (vigor 1900-01-01). -/
def pedidoCompleto (util : Nat → Bool) (abrangido : Bool) (diaApresentacao : Nat) (p : Pedido6) : Bool :=
  p.identificacaoENascimento && (!abrangido || p.estabelecimentoEnsino) && p.atividadeELocal && p.sinopse &&
  p.duracao && p.horasDiariasSemanais && p.pessoaVigilancia &&
  p.fichaAptidao && (!abrangido || p.declaracaoHorarioEscolar) && p.autorizacaoRepresentantes &&
  (p.pareceresRecebidos ||
    (match p.diaPedidoParecer with
     | some s => decide (5 ≤ diasUteisAntes util s diaApresentacao)
     | none => false)) &&
  (!p.parecerDesfavoravel || p.apreciacaoPromotora)

/-! ## Art. 7 — decision of the CPCJ -/

/-- Source: Lei 105/2009 [corpo] art. 7 n.ºs 2-3 (vigor 1900-01-01). The CPCJ authorises if activity, type and hours
respect the previous articles and do not harm the minor (judgment); it may require supervision by a legal representative
or adult appointed by them. -/
def podeAutorizar (respeitaArtigosAnteriores naoPrejudica : Bool) : Bool := respeitaArtigosAnteriores && naoPrejudica

/-- Source: Lei 105/2009 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Decision within 20 days of the application. -/
def prazoDecisao7 (entrada : Nat) : Nat := entrada + 20

/-- Source: Lei 105/2009 [corpo] art. 7 n.ºs 5-6 (vigor 1900-01-01). Outcome: an express decision on time stands; if
none by the deadline, the application is granted when documents 6 n.º 2 a)-d) are favourable or the minor is no longer
in compulsory schooling, and refused otherwise. -/
def deferido7 (entrada : Nat) (decisao : Option (Nat × Bool)) (docsFavoraveis jaNaoAbrangido : Bool) : Bool :=
  match decisao with
  | some (dia, sentido) => if dia ≤ prazoDecisao7 entrada then sentido else docsFavoraveis || jaNaoAbrangido
  | none => docsFavoraveis || jaNaoAbrangido

theorem tacito_ignora_documentos (e : Nat) :
    deferido7 e none false true = true ∧ deferido7 e none false false = false := ⟨rfl, rfl⟩

/-! ## Art. 8 — communication procedure -/

/-- Written communication to the CPCJ at least five business days before the start, counted back
(«com a antecedência mínima de cinco dias úteis»), with the elements of 6 n.º 1, dates and hours,
and documents 6 n.º 2 a)-c).

Source: Lei 105/2009 [corpo] art. 8 n.ºs 1-2 (vigor 1900-01-01). -/
def comunicacaoValida (util : Nat → Bool) (diaComunicacao diaInicio : Nat)
    (elementos datasEHoras documentosAC : Bool) : Bool :=
  decide (5 ≤ diasUteisAntes util diaComunicacao diaInicio) && elementos && datasEHoras &&
    documentosAC

/-- For a start on Friday 20 March 2026, a communication on Sunday the 15th is too late and one on
Friday the 13th is in time. -/
example :
    let valida := fun dia : Date => comunicacaoValida Law.Prazos.pt.biz dia.toDays
      (Date.toDays ⟨2026, 3, 20⟩) true true true
    valida ⟨2026, 3, 15⟩ = false ∧ valida ⟨2026, 3, 13⟩ = true := by decide +kernel

/-! ## Art. 10 — change of school timetable or results -/

/-- Source: Lei 105/2009 [corpo] art. 10 n.º 3 (vigor 1900-01-01). After a timetable change (or a new school year), the
activity may continue only if the promoter adjusts the schedule to art. 3 n.ºs 2-3 and tells the school and CPCJ. -/
def podeProsseguir10 (horarioAjustado comunicado : Bool) : Bool := horarioAjustado && comunicado

/-- Source: Lei 105/2009 [corpo] art. 10 n.º 6 (vigor 1900-01-01). Revocation when, after notice under n.º 5, no change
is presented or it is not adequate to correct the situation. -/
def revoga10 (notificado alteracaoApresentada adequada : Bool) : Bool :=
  notificado && (!alteracaoApresentada || !adequada)

/-- Source: Lei 105/2009 [corpo] art. 10 n.º 8 (vigor 1900-01-01). The revocation takes effect 30 days after notification,
unless there are serious risks, in which case on the date set by the CPCJ. -/
def efeitosRevogacao (notificacao : Nat) (riscosGraves : Option Nat) : Nat :=
  match riscosGraves with
  | some d => d
  | none => notificacao + 30

/-- Source: Lei 105/2009 [corpo] art. 10 n.º 9 (vigor 1900-01-01). Violation of n.º 3: grave; accessory sanctions of
art. 2 n.º 4 only on recidivism with dolo or gross negligence. -/
def coima10 : Nat → Option Grav
  | 3 => some .grave
  | _ => none

def acessorias10 (reincidencia doloOuNegligenciaGrosseira : Bool) : Bool := reincidencia && doloOuNegligenciaGrosseira

/-! ## Art. 14 — training plan -/

/-- Source: Lei 105/2009 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Workers and their representatives may give an opinion
on the diagnosis and draft plan within 15 days of receiving them. -/
def parecerTempestivo14 (conhecimento parecer : Nat) : Bool := decide (parecer ≤ conhecimento + 15)

/-- Source: Lei 105/2009 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Violation of n.º 1 (information duty): grave. -/
def coima14 : Nat → Option Grav
  | 1 => some .grave
  | _ => none

/-! ## Art. 16 — período de laboração -/

inductive TipoAut16 | amplitude | continua
  deriving DecidableEq, Repr

structure Autorizacao16 where
  tipo : TipoAut16
  /-- for `amplitude`: authorised start and end hours -/
  inicio : Nat
  fim : Nat
  concessao : Date
  validadeAnos : Nat

/-- Source: Lei 105/2009 [corpo] art. 16 n.º 4 (vigor 2023-05-01). An authorisation of n.ºs 2 or 3 is valid at most five
years. -/
def autorizacaoVigente (a : Autorizacao16) (hoje : Date) : Bool :=
  decide (a.validadeAnos ≤ 5) && decide (a.concessao ≤ hoje) && decide (hoje < Law.Prazos.addMonths a.concessao (12 * a.validadeAnos))

/-- Source: Lei 105/2009 [corpo] art. 16 n.ºs 1-3, 7 (vigor 2023-05-01). The establishment may operate between `inicio`
and `fim` (hours) iff within 7–20 h, or within a valid wider-span authorisation, or under a valid continuous-operation
authorisation; otherwise grave contra-ordenação. -/
def laboracaoPermitida (inicio fim : Nat) (aut : Option Autorizacao16) (hoje : Date) : Bool :=
  (decide (7 ≤ inicio) && decide (fim ≤ 20)) ||
  (match aut with
   | some a => autorizacaoVigente a hoje &&
       (a.tipo == .continua || (decide (a.inicio ≤ inicio) && decide (fim ≤ a.fim)))
   | none => false)

def coima16 (n : Nat) : Option Grav := if 1 ≤ n ∧ n ≤ 3 then some .grave else none

/-- Source: Lei 105/2009 [corpo] art. 16 n.º 5 a)-d) (vigor 2023-05-01). The application is instructed with the workers'
representatives' opinion or, 10 days after the consultation, proof of the request; draft schedule; licence; proof of
regular tax and social-security status. -/
def instrucao16 (parecer : Bool) (diaConsulta diaRequerimento : Nat) (horario licenca contributiva : Bool) : Bool :=
  (parecer || decide (diaConsulta + 10 ≤ diaRequerimento)) && horario && licenca && contributiva

/-! ## Arts. 17, 18, 20 — verification of sickness -/

/-- Hour stamps (h) and day numbers (d) of the CVIT procedure. -/
structure Verificacao17 where
  recepcaoH : Nat
  convocacaoH : Nat
  diaConvocacao : Nat
  diaExame : Nat
  exameH : Nat
  resultadoH : Nat

/-- Source: Lei 105/2009 [corpo] art. 17 n.º 4 a)-b), n.º 7 (vigor 1900-01-01). Social security convokes (and tells the
employer) within 48 h of the request, for one of the three business days following the convocation; result to both
parties within 24 h of the exam. -/
def prazos17 (util : Nat → Bool) (v : Verificacao17) : Bool :=
  decide (v.convocacaoH ≤ v.recepcaoH + 48) &&
  util v.diaExame && decide (1 ≤ diasUteis util v.diaConvocacao v.diaExame) &&
  decide (diasUteis util v.diaConvocacao v.diaExame ≤ 3) &&
  decide (v.resultadoH ≤ v.exameH + 24)

/-- Source: Lei 105/2009 [corpo] art. 17 n.º 4 c) ii), n.º 5 (vigor 1900-01-01). The worker unable to attend for a valid
reason tells social security within 24 h of receiving the convocation; one unable to leave home, by the exam date or,
if impossible, within 24 h after it. -/
def avisoTempestivo17 (impedidoDeSair : Bool) (recebeuConvocatoriaH exameH avisoH : Nat) (impossivelAteExame : Bool) :
    Bool :=
  if impedidoDeSair then
    if impossivelAteExame then decide (avisoH ≤ exameH + 24) else decide (avisoH ≤ exameH)
  else decide (avisoH ≤ recebeuConvocatoriaH + 24)

/-- Source: Lei 105/2009 [corpo] art. 17 n.º 6 (vigor 1900-01-01). New exam within 48 h, at home if necessary. -/
def novoExameTempestivo (avisoH novoExameH : Nat) : Bool := decide (novoExameH ≤ avisoH + 48)

/-- Source: Lei 105/2009 [corpo] art. 17 n.º 8 a)-b) (vigor 1900-01-01). Impossibility of the CVIT, or non-holding of the
exam, is communicated to the employer within 24 h of receiving the request. -/
def comunicacaoImpossibilidade17 (recepcaoH comunicacaoH : Nat) : Bool := decide (comunicacaoH ≤ recepcaoH + 24)

inductive EfeitoFalta | faltasInjustificadas | contaComoFerias | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 105/2009 [corpo] art. 17 n.º 4 c) iii) (vigor 1900-01-01). Non-attendance without a valid reason: the
days of alleged sickness may count as unjustified absences or, in holidays, are counted in the holidays. -/
def efeitoNaoComparencia (compareceu motivoAtendivel emFerias : Bool) : EfeitoFalta :=
  if compareceu || motivoAtendivel then .nenhum
  else if emFerias then .contaComoFerias else .faltasInjustificadas

/-- Source: Lei 105/2009 [corpo] art. 18 n.º 1 a)-b) (vigor 1900-01-01). The employer may appoint its own doctor (with no
previous contractual link) if told the CVIT is impossible, or 48 h passed after the request with no convocation notice, or
told the exam was not held within the period of 17 n.º 4 a) or n.º 6. -/
def podeDesignarMedico (semVinculoAnterior informadoImpossibilidade : Bool) (requerimentoH agoraH : Nat)
    (convocacaoComunicadaH : Option Nat) (exameNaoRealizadoNoPrazo : Bool) : Bool :=
  semVinculoAnterior &&
  (informadoImpossibilidade || exameNaoRealizadoNoPrazo ||
    (decide (requerimentoH + 48 ≤ agoraH) &&
      match convocacaoComunicadaH with
      | none => true
      | some c => decide (agoraH < c)))

/-- Source: Lei 105/2009 [corpo] art. 20 n.ºs 1-3, 5 (vigor 1900-01-01). Re-assessment: requested within 24 h of knowing
the result and told to the other party the same day, naming a doctor or waiving; the other party may name one within
24 h; the commission re-assesses and communicates within 8 days of receiving the request. -/
def reavaliacao20 (conhecimentoH pedidoH : Nat) (comunicadoMesmoDia designaOuPrescinde : Bool)
    (recepcao comunicacaoResultado : Nat) : Bool :=
  decide (pedidoH ≤ conhecimentoH + 24) && comunicadoMesmoDia && designaOuPrescinde &&
  decide (comunicacaoResultado ≤ recepcao + 8)

def designacaoContraparte20 (conhecimentoPedidoH designacaoH : Nat) : Bool := decide (designacaoH ≤ conhecimentoPedidoH + 24)

/-! ## Art. 25 — unemployment benefits -/

/-- Source: Lei 105/2009 [corpo] art. 25 n.ºs 1, 3 (vigor 1900-01-01). Entitlement during the suspension for unpaid
wages; also for unpaid wages during a suspension for a fact of the employer or a closure of at least 15 days, or unpaid
crisis compensation; always subject to the general unemployment-protection conditions (n.º 4, input). -/
def direito25 (suspendeuPorFaltaPagamento : Bool) (diasSuspensaoOuEncerramento : Nat) (retribuicaoEmFalta : Bool)
    (compensacaoCriseEmFalta condicoesGerais : Bool) : Bool :=
  condicoesGerais &&
  (suspendeuPorFaltaPagamento || (retribuicaoEmFalta && decide (15 ≤ diasSuspensaoOuEncerramento)) ||
    compensacaoCriseEmFalta)

/-- Source: Lei 105/2009 [corpo] art. 25 n.º 2 (vigor 1900-01-01). For the period of the arrears: on request, with the
employer's declaration (within 5 days) or, if refused, that of the labour inspectorate; at most one subsidy per three
unpaid monthly wages. -/
def maxSubsidiosMora (requerido declaracao : Bool) (mesesNaoRecebidos : Nat) : Nat :=
  if requerido && declaracao then mesesNaoRecebidos / 3 else 0

def declaracaoEmpregadorTempestiva (pedido declaracao : Nat) : Bool := decide (declaracao ≤ pedido + 5)

theorem mora_menos_de_tres_nada (m : Nat) (r d : Bool) (h : m < 3) : maxSubsidiosMora r d m = 0 := by
  unfold maxSubsidiosMora; split <;> omega

/-! ## Arts. 26–30 — suspension of executions -/

/-- Source: Lei 105/2009 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Fiscal execution is suspended if the debtor, a worker
with wages in arrears for more than 15 days, proves that this caused the non-payment. -/
def suspendeExecucaoFiscal (diasMora : Nat) (nexoProvado : Bool) : Bool := decide (15 < diasMora) && nexoProvado

/-- Source: Lei 105/2009 [corpo] art. 26 n.º 2 (vigor 1900-01-01). The suspension lasts until two months after the
wages are regularised. -/
def fimSuspensaoFiscal (regularizacao : Date) : Date := Law.Prazos.addMonths regularizacao 2

/-- Source: Lei 105/2009 [corpo] art. 27 n.ºs 1-2 (vigor 1900-01-01). Sale of attached or pledged goods is suspended if
the debt relates to their acquisition, the goods are the worker's permanent home or indispensable household goods in
it, and the worker proves the default is due to wages in arrears for more than 15 days. -/
def suspendeVenda (dividaDeAquisicao residenciaOuImprescindivel nexoProvado : Bool) (diasMora : Nat) : Bool :=
  dividaDeAquisicao && residenciaOuImprescindivel && nexoProvado && decide (15 < diasMora)

/-- Source: Lei 105/2009 [corpo] art. 28 (vigor 1900-01-01). Eviction for unpaid rent is suspended if the worker proves
the default is due to wages in arrears for more than 15 days. -/
def suspendeDespejo (causaFaltaRendas nexoProvado : Bool) (diasMora : Nat) : Bool :=
  causaFaltaRendas && nexoProvado && decide (15 < diasMora)

/-- Source: Lei 105/2009 [corpo] art. 30 n.ºs 1-2 (vigor 1900-01-01). When the Fundo de Socorro Social did not pay, the
suspension ends 8 days after the worker receives the wages; if not received, one year after it began, unless a court
action for them is pending, in which case on coercive payment or impossibility (date, input). Day numbers; `inicio`
as a date for the year. -/
def fimSuspensaoInstancia (inicio : Date) (recebimento : Option Date) (acaoPendente : Option Date) : Date :=
  match recebimento with
  | some r => Date.addDays r 8
  | none =>
    match acaoPendente with
    | some d => d
    | none => Law.Prazos.addMonths inicio 12

/-- Source: Lei 105/2009 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Once continuation is requested, the debtor has 10 days
from notification to prove payment or deposit of the instalments or rents in arrears. -/
def provaTempestiva30 (notificacao prova : Nat) : Bool := decide (prova ≤ notificacao + 10)

/-! ## Art. 32 — annual social report -/

/-- Source: Lei 105/2009 [corpo] art. 32 n.ºs 3-4 (vigor 2019-03-22). Representatives and individually concerned
workers may raise irregularities within 15 days of being informed. -/
def correcaoTempestiva32 (conhecimento pedido : Nat) : Bool := decide (pedido ≤ conhecimento + 15)

/-- Source: Lei 105/2009 [corpo] art. 32 n.º 6 (vigor 2019-03-22). Unions and employers' associations may request the
report up to 10 days before the start of the delivery period. -/
def pedidoTempestivo32 (pedido inicioPrazo : Nat) : Bool := decide (pedido + 10 ≤ inicioPrazo)

/-- Source: Lei 105/2009 [corpo] art. 32 n.º 9 (vigor 2019-03-22). The employer keeps the report sent for five years. -/
def conservarAte32 (envio : Date) : Date := Law.Prazos.addMonths envio 60

/-- Source: Lei 105/2009 [corpo] art. 32 n.º 8 (vigor 2019-03-22). Information to representatives is stripped of names
(sex kept), except pay data for unions and the statistics service. -/
def deveSerAnonimizada (destinatarioSindicatoOuEstatistica eRemuneracao : Bool) : Bool :=
  !(destinatarioSindicatoOuEstatistica && eRemuneracao)

/-- Source: Lei 105/2009 [corpo] art. 32 n.º 10 (vigor 2019-03-22). Violation of n.º 8 (employer's part): muito grave;
n.º 5: grave; n.ºs 3, 4 and 9: leve. -/
def coima32 : Nat → Option Grav
  | 8 => some .mg
  | 5 => some .grave
  | 3 => some .leve
  | 4 => some .leve
  | 9 => some .leve
  | _ => none

/-! ## Arts. 32-A, 32-B — group time-bank referendum -/

inductive Representante | comissaoTrabalhadores | comissaoIntersindical | comissaoSindical | delegadoSindical
  deriving DecidableEq, Repr

def Representante.ordem : Representante → Nat
  | .comissaoTrabalhadores => 0 | .comissaoIntersindical => 1 | .comissaoSindical => 2 | .delegadoSindical => 3

/-- Source: Lei 105/2009 [corpo] art. 32-A n.º 2 (vigor 2019-10-01). The representatives to inform, by order of
precedence: the first existing one in the list. -/
def representanteRelevante (existentes : List Representante) : Option Representante :=
  [Representante.comissaoTrabalhadores, .comissaoIntersindical, .comissaoSindical, .delegadoSindical].find?
    (fun r => existentes.contains r)

/-- Source: Lei 105/2009 [corpo] art. 32-A n.º 1 (vigor 2019-10-01). Convened at least 20 days before, with copy to the
labour inspectorate. -/
def convocatoriaValida (convocacao referendo : Nat) (copiaInspecao : Bool) : Bool :=
  decide (convocacao + 20 ≤ referendo) && copiaInspecao

/-- Source: Lei 105/2009 [corpo] art. 32-A n.º 3 (vigor 2019-10-01). Without representatives, the workers may within five
business days of the information appoint a committee of at most 3 members (regime covering ≤ 5 workers) or 5 (more). -/
def maxMembrosComissao (trabalhadores : Nat) : Nat := if trabalhadores ≤ 5 then 3 else 5

def comissaoValida (util : Nat → Bool) (informacao designacao trabalhadores membros : Nat) : Bool :=
  dentroDeUteis util informacao 5 designacao && decide (1 ≤ membros) &&
  decide (membros ≤ maxMembrosComissao trabalhadores)

/-- Source: Lei 105/2009 [corpo] art. 32-B n.º 1 (vigor 2019-10-01). Special procedure: micro-enterprise or fewer than 10
workers covered, and no workers' representatives. -/
def procedimentoMicro (microempresa : Bool) (abrangidos : Nat) (haRepresentantes : Bool) : Bool :=
  (microempresa || decide (abrangidos < 10)) && !haRepresentantes

/-- Source: Lei 105/2009 [corpo] art. 32-B n.ºs 2-3 (vigor 2019-10-01). The inspectorate sets the date within 10 business
days of the request; if no date is set within 90 days, the employer may set it itself. -/
def inspecaoNoPrazo (util : Nat → Bool) (requerimento notificacao : Nat) : Bool :=
  dentroDeUteis util requerimento 10 notificacao

/-- From Friday, 9 January 2026: five business days end on Friday the 16th, and ten on the 23rd. -/
example :
    [16, 17].map (fun d => comissaoValida bizW (Date.toDays ⟨2026, 1, 9⟩)
      (Date.toDays ⟨2026, 1, d⟩) 5 1) = [true, false] ∧
    [23, 24].map (fun d => inspecaoNoPrazo bizW (Date.toDays ⟨2026, 1, 9⟩)
      (Date.toDays ⟨2026, 1, d⟩)) = [true, false] := by decide +kernel

def empregadorPodeMarcar (requerimento hoje : Nat) (dataMarcada : Bool) : Bool :=
  !dataMarcada && decide (requerimento + 90 ≤ hoje)

/-- Source: Lei 105/2009 [corpo] art. 32-B n.º 4 (vigor 2019-10-01). Workers are told in writing 20
days before the referendum. -/
def comunicacaoTrabalhadores32B (comunicacao referendo : Nat) : Bool := decide (comunicacao + 20 ≤ referendo)

/-- The day the regime starts is set at least five business days ahead, counted back from it («com a
antecedência mínima de cinco dias úteis»).

Source: Lei 105/2009 [corpo] art. 32-B n.º 7 (vigor 2019-10-01). -/
def inicioRegime32B (util : Nat → Bool) (aprovado : Bool) (designacao inicio : Nat) : Bool :=
  aprovado && decide (5 ≤ diasUteisAntes util designacao inicio)

end Law.Acts.Lei_105_2009.P007
