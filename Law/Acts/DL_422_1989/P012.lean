import Law.Common
import Law.Prazos.Counting

/-!
# DL 422/1989 (Lei do Jogo): sanctions for concessionaires, casino staff, players and related games

## Articles formalized
Cap. IX sec. II (concessionaires): 128, 129, 130, 134 (voluntary payment), 137 (prescription).
Cap. IX sec. III (casino staff): 139, 140, 141, 142. Sec. IV (players): 144, 145, 147, 148.
Cap. XI (games akin to games of chance): 161 (prohibitions), 163 (contra-ordenações, accessory sanctions),
164-A (distribution of the coimas).

## Modelling choices and readings
* Amounts are in escudos (`$00`), exactly as written in the 1989 text (2500000$00 = `2500000`); no conversion to euros.
  "Até X" is an upper bound `≤ X`; a fine must also be positive.
* Art. 128/129/130: "por cada infracção" / "por cada dia" makes the cap per unit; the total cap for several units is
  the unit cap times the number of units. Art. 130 n.º 1 c) and d) only apply when the Inspecção-Geral de Jogos has
  NOT authorised; h) only when the violation was recognised under art. 77 n.º 5. Where these conditions fail the
  item is not an infraction under n.º 1 (`none`). Art. 130 n.º 2 is the residual frame (600000$00) for violations
  not sanctioned in the preceding provisions.
* Art. 129: the director, «ou de um substituto, quando em funções»: if a substitute is acting, his
  presence is what counts, otherwise the director's. The infraction needs the absence, during
  opening hours or revenue counting, without a reason communicated beforehand to the inspection
  service.
* Arts. 139-148: each frame is data (`Frame`): coima min/max, kind and maximum duration of the accessory sanction
  (interdição do exercício da profissão for staff, proibição/interdição de entrada nas salas for players),
  loss of the loaned sum (art. 147), whether attempt and negligence are expressly punishable. The text says nothing
  about negligence where it is silent; this is recorded as `false` = "not expressly punishable", not as a ruling that
  it is excluded. "Até um ano" is read as at most one year (`years 1`), distinct from `days 365`.
* Art. 134: the first 30-day window runs from the notification of the fine (counted by adding 30 days to the notification
  date). "Ou, tendo havido recurso hierárquico" is read as an alternative: with an appeal, the window is the one after
  notification of the decision, and only if the appeal was dismissed.
* Art. 137: the five years are counted from a start date the article does not give (an input). They
  last until the end of the fifth anniversary (Código Civil, art. 279 c)), so the infraction is
  prescribed from the next day on. A 29 February start is compared by date key, so the last day is
  28 February.
* Art. 161 n.º 2: «publicação periódica há mais de um ano» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the year ends.
* Art. 161: n.º 1 prohibits profit-making entities from running akin games unless the game is a contest organised by a
  newspaper, magazine, radio or television station, or a publicity contest; n.º 2 restricts the cost to the player of
  these contests; n.º 3 (themes, prizes) is read as applying to all akin games. Non-profit entities are not touched by
  n.º 1/2.
* Art. 163: n.º 1's coima frame is in the RJCE (not in the DB text) and is not encoded; n.º 2 is revoked; n.º 3
  seizure needs the RJCE preconditions (a `Bool` input); n.º 4 is read as applying to contra-ordenações under n.º 1.
* Art. 164-A: the split is exact (in units of 10⁻⁵ of the currency unit, as `Law.scaled`), without rounding, which the
  article does not specify. It covers only the coimas of Cap. XI.

## Findings
None.

## Left out
Arts. 128, 130 content of the referred duties (arts. 16, 27, 30, 32, 50, 52, 62, 63, 73, 77, 82, 83) is not
restated: they are inputs. The RJCE coima amounts for art. 163 n.º 1.
-/

namespace Law.Acts.DL_422_1989.P012

open Law

/-! ## Cap. IX, sec. II: concessionaires -/

/-- Source: DL 422/1989 [corpo] art. 128 (vigor 1990-01-01). Maximum multa per infraction of arts. 62-63 (escudos). -/
def maxMulta128 : Nat := 2500000

/-- Source: DL 422/1989 [corpo] art. 128 (vigor 1990-01-01). A multa for `n` infractions of arts. 62/63 is admissible
when it is positive and at most `n` times the per-infraction cap. -/
def multa128Ok (n : Nat) (multa : Nat) : Prop := 0 < multa ∧ multa ≤ n * maxMulta128

/-- Source: DL 422/1989 [corpo] art. 129 (vigor 1990-01-01). Maximum multa per day of unjustified absence (escudos). -/
def maxMulta129PorDia : Nat := 400000

/-- Source: DL 422/1989 [corpo] art. 129 (vigor 1990-01-01). The game-service director is absent: if a substitute is
acting (`substitutoEmFuncoes`) it is his presence that counts, otherwise the director's. -/
def ausenciaDirector (directorPresente substitutoEmFuncoes substitutoPresente : Bool) : Bool :=
  if substitutoEmFuncoes then !substitutoPresente else !directorPresente

/-- Source: DL 422/1989 [corpo] art. 129 (vigor 1990-01-01). A day is an infraction when, during opening of the gaming
rooms or revenue counting, the director (or acting substitute) is absent from the casino without a reason communicated
beforehand to the inspection service. -/
def infraccao129 (salasAbertasOuContagem directorPresente substitutoEmFuncoes substitutoPresente
    motivoComunicadoPreviamente : Bool) : Bool :=
  salasAbertasOuContagem && ausenciaDirector directorPresente substitutoEmFuncoes substitutoPresente
    && !motivoComunicadoPreviamente

/-- Source: DL 422/1989 [corpo] art. 129 (vigor 1990-01-01). Multa for `dias` days of infraction: positive and at most
400000$00 per day. -/
def multa129Ok (dias : Nat) (multa : Nat) : Prop := 0 < multa ∧ multa ≤ dias * maxMulta129PorDia

/-- Violations that art. 130 n.º 1 lists (a to h), each with the conditions the item itself adds, plus the residual
case of n.º 2. -/
inductive Infraccao130 where
  | a_art16
  | b_art27_n4a6
  /-- c): afectações of art. 30 n.º 1 and 3; `autorizada` = authorised by the IGJ. -/
  | c_art30_afectacao (autorizada : Bool)
  /-- d): exploration of games under art. 32 n.º 2; `autorizada` = authorised by the IGJ. -/
  | d_art32_n2 (autorizada : Bool)
  | e_art50_n1
  | f_art52_n1_4_6
  | g_art73
  /-- h): violation of art. 77 n.º 3; `reconhecida` = recognised under art. 77 n.º 5. -/
  | h_art77_n3 (reconhecida : Bool)
  /-- n.º 2: a violation of the diploma not sanctioned in the preceding provisions, of IGJ regulations (art. 95 n.º 2),
  or a missed deadline for legal or contractual obligations. -/
  | residual
  deriving DecidableEq, Repr

/-- Source: DL 422/1989 [corpo] art. 130 n.º 1 and 2 (vigor 1990-01-01). Maximum multa for the infraction in escudos
(2000000$00 for the n.º 1 items, 600000$00 per infraction for n.º 2); `none` when the item's own condition makes it
no infraction (authorised afectação/exploration, unrecognised art. 77 n.º 3 violation). -/
def maxMulta130 : Infraccao130 → Option Nat
  | .c_art30_afectacao autorizada => if autorizada then none else some 2000000
  | .d_art32_n2 autorizada => if autorizada then none else some 2000000
  | .h_art77_n3 reconhecida => if reconhecida then some 2000000 else none
  | .residual => some 600000
  | _ => some 2000000

/-- Source: DL 422/1989 [corpo] art. 130 n.º 1 and 2 (vigor 1990-01-01). A multa of `m` for one infraction is
admissible when the item is an infraction and `0 < m ≤` its cap. -/
def multa130Ok (i : Infraccao130) (m : Nat) : Prop :=
  match maxMulta130 i with
  | some cap => 0 < m ∧ m ≤ cap
  | none => False

/-- The residual n.º 2 cap is strictly below every n.º 1 cap. -/
theorem residual_below_n1 (i : Infraccao130) (c : Nat) (h : maxMulta130 i = some c) (hi : i ≠ .residual) :
    600000 < c := by
  cases i <;> simp [maxMulta130] at h hi <;> (try split at h) <;> simp_all <;> omega

/-- The caps of arts. 128 (2500000$00), 130 n.º 1 (2000000$00), 130 n.º 2 (600000$00) and 129 per day (400000$00)
are strictly decreasing. -/
theorem multa_caps_ordered :
    maxMulta129PorDia < 600000 ∧ 600000 < 2000000 ∧ 2000000 < maxMulta128 := by
  unfold maxMulta129PorDia maxMulta128; omega

/-- Authorised afectações (art. 130 n.º 1 c)) are not an infraction at all: no multa is admissible. -/
theorem authorised_afectacao_not_punishable (m : Nat) : ¬ multa130Ok (.c_art30_afectacao true) m := by
  simp [multa130Ok, maxMulta130]

/-- Source: DL 422/1989 [corpo] art. 134 (vigor 1900-01-01). A voluntary payment of a multa on `pagamento` is allowed
if: without a hierarchical appeal (`recurso = none`), it falls within 30 days of the notification of the multa; with an
appeal `some (notificacaoDecisao, naoProvido)`, only if the appeal was dismissed (`naoProvido`) and payment falls within
30 days of the notification of that decision. -/
def pagamentoVoluntarioOk (notificacao : Date) (recurso : Option (Date × Bool)) (pagamento : Date) : Prop :=
  match recurso with
  | none => notificacao ≤ pagamento ∧ pagamento ≤ notificacao.addDays 30
  | some (decisao, naoProvido) =>
      naoProvido = true ∧ decisao ≤ pagamento ∧ pagamento ≤ decisao.addDays 30

/-- Without an appeal, the 30th day after notification is still in time and the 31st is not. -/
theorem pagamento_sem_recurso_fronteira :
    pagamentoVoluntarioOk ⟨2024, 1, 10⟩ none ⟨2024, 2, 9⟩ ∧
    ¬ pagamentoVoluntarioOk ⟨2024, 1, 10⟩ none ⟨2024, 2, 10⟩ := by
  unfold pagamentoVoluntarioOk; decide

/-- If the appeal was upheld, there is no voluntary-payment window (the article gives none). -/
theorem recurso_provido_sem_prazo (n d p : Date) : ¬ pagamentoVoluntarioOk n (some (d, false)) p := by
  simp [pagamentoVoluntarioOk]

/-- Source: DL 422/1989 [corpo] art. 137 (vigor 1900-01-01). The infraction (art. 128-134 section) is prescribed at
`hoje` when five years have run from `inicio`, which is after the fifth anniversary.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def prescrita (inicio hoje : Date) : Prop := inicio.key + 50000 < hoje.key

instance (a b : Date) : Decidable (prescrita a b) := inferInstanceAs (Decidable (_ < _))

/-- Prescription is irreversible: once prescribed, later dates stay prescribed. -/
theorem prescrita_mono (i h h' : Date) (hp : prescrita i h) (hle : h.key ≤ h'.key) : prescrita i h' := by
  unfold prescrita at *; omega

/-- On the fifth anniversary the infraction is not yet prescribed; on the next day it is. -/
theorem prescrita_fronteira :
    ¬ prescrita ⟨2020, 3, 15⟩ ⟨2025, 3, 15⟩ ∧ prescrita ⟨2020, 3, 15⟩ ⟨2025, 3, 16⟩ := by
  unfold prescrita Date.key; decide

/-! ## Cap. IX, sec. III and IV: staff and players -/

/-- Duration of an accessory sanction: days or years (the statute says "até 90 dias", "até um ano"). -/
inductive Span where
  | days (n : Nat)
  | years (n : Nat)
  deriving DecidableEq, Repr

/-- Kind of accessory sanction. -/
inductive Acessoria where
  /-- interdição do exercício da profissão -/
  | interdicaoProfissao
  /-- proibição/interdição de entrada (de acesso) nas salas de jogos -/
  | proibicaoEntrada
  deriving DecidableEq, Repr

/-- A sanction frame: coima bounds (escudos), accessory sanction and maximum duration, loss of the loaned sum, and
whether the article expressly makes attempt/negligence punishable. -/
structure Frame where
  coimaMin : Nat
  coimaMax : Nat
  acessoria : Acessoria
  acessoriaMax : Span
  perdaQuantiaMutuada : Bool := false
  tentativaPunivel : Bool := false
  negligenciaExpressamentePunivel : Bool := false
  deriving DecidableEq, Repr

/-- Which of the art. 82 duties was violated (art. 139). -/
inductive Art82 where
  | b
  | c
  deriving DecidableEq, Repr

/-- Source: DL 422/1989 [corpo] art. 139 (vigor 1990-01-01). Violation of art. 82 b) or c): coima 10000$00 to
100000$00 and interdição do exercício da profissão até 90 dias (b) or até 60 dias (c). -/
def frame139 : Art82 → Frame
  | .b => { coimaMin := 10000, coimaMax := 100000, acessoria := .interdicaoProfissao, acessoriaMax := .days 90 }
  | .c => { coimaMin := 10000, coimaMax := 100000, acessoria := .interdicaoProfissao, acessoriaMax := .days 60 }

/-- Source: DL 422/1989 [corpo] art. 140 (vigor 1990-01-01). Violation of art. 83 a) or d): coima 50000$00 to 500000$00
and interdição até um ano (n.º 1); attempt punishable (n.º 2). -/
def frame140 : Frame :=
  { coimaMin := 50000, coimaMax := 500000, acessoria := .interdicaoProfissao, acessoriaMax := .years 1,
    tentativaPunivel := true }

/-- Source: DL 422/1989 [corpo] art. 141 (vigor 1990-01-01). Violation of art. 83 b): coima 50000$00 to 500000$00 and
interdição até dois anos (n.º 1); negligence and attempt punishable (n.º 2). -/
def frame141 : Frame :=
  { coimaMin := 50000, coimaMax := 500000, acessoria := .interdicaoProfissao, acessoriaMax := .years 2,
    tentativaPunivel := true, negligenciaExpressamentePunivel := true }

/-- Source: DL 422/1989 [corpo] art. 142 (vigor 1990-01-01). Violation of art. 83 c) or e): coima 10000$00 to 100000$00
and interdição até 180 dias (n.º 1); negligence and attempt punishable (n.º 2). -/
def frame142 : Frame :=
  { coimaMin := 10000, coimaMax := 100000, acessoria := .interdicaoProfissao, acessoriaMax := .days 180,
    tentativaPunivel := true, negligenciaExpressamentePunivel := true }

/-- Source: DL 422/1989 [corpo] art. 144 (vigor 1990-01-01). Not observing the rules of a game: coima 50000$00 to
500000$00 and proibição de entrada nas salas até dois anos (n.º 1); attempt punishable (n.º 2). -/
def frame144 : Frame :=
  { coimaMin := 50000, coimaMax := 500000, acessoria := .proibicaoEntrada, acessoriaMax := .years 2,
    tentativaPunivel := true }

/-- Source: DL 422/1989 [corpo] art. 145 (vigor 1990-01-01). Violation of art. 52 n.º 3 (privacy): coima 20000$00 to
100000$00 and proibição de entrada até dois anos (n.º 1); attempt punishable (n.º 2). -/
def frame145 : Frame :=
  { coimaMin := 20000, coimaMax := 100000, acessoria := .proibicaoEntrada, acessoriaMax := .years 2,
    tentativaPunivel := true }

/-- Source: DL 422/1989 [corpo] art. 147 (vigor 1990-01-01). Granting loans in casinos: coima 50000$00 to 500000$00,
loss of the sum lent and interdição de acesso até dois anos (n.º 1); attempt and negligence punishable (n.º 2). -/
def frame147 : Frame :=
  { coimaMin := 50000, coimaMax := 500000, acessoria := .proibicaoEntrada, acessoriaMax := .years 2,
    perdaQuantiaMutuada := true, tentativaPunivel := true, negligenciaExpressamentePunivel := true }

/-- Source: DL 422/1989 [corpo] art. 148 (vigor 1990-01-01). Acts disturbing the normal course of the game: coima
50000$00 to 500000$00 and proibição de entrada até um ano. -/
def frame148 : Frame :=
  { coimaMin := 50000, coimaMax := 500000, acessoria := .proibicaoEntrada, acessoriaMax := .years 1 }

/-- Whether a span is within a maximum span of the same unit; spans in different units are compared in days
(a year is 365 days here, only as a comparison convention). -/
def Span.toDays : Span → Nat
  | .days n => n
  | .years n => 365 * n

/-- A sanction applied under `f`: coima within `[min, max]` and accessory sanction (kind, duration) within the maximum.
Where the text says "até", the duration may be zero (no accessory sanction). -/
def Frame.sancaoOk (f : Frame) (coima : Nat) (k : Acessoria) (dur : Span) : Prop :=
  f.coimaMin ≤ coima ∧ coima ≤ f.coimaMax ∧ k = f.acessoria ∧ dur.toDays ≤ f.acessoriaMax.toDays

/-- Punishability of a conduct under a frame: consummated is always punishable; attempt only if the frame says so;
negligent conduct only if the frame expressly says so. -/
def Frame.punivel (f : Frame) (tentativa negligente : Bool) : Bool :=
  (!tentativa || f.tentativaPunivel) && (!negligente || f.negligenciaExpressamentePunivel)

/-- Every frame in this batch has a well-formed coima interval (min ≤ max). -/
theorem frames_wellformed :
    (frame139 .b).coimaMin ≤ (frame139 .b).coimaMax ∧ (frame139 .c).coimaMin ≤ (frame139 .c).coimaMax ∧
    frame140.coimaMin ≤ frame140.coimaMax ∧ frame141.coimaMin ≤ frame141.coimaMax ∧
    frame142.coimaMin ≤ frame142.coimaMax ∧ frame144.coimaMin ≤ frame144.coimaMax ∧
    frame145.coimaMin ≤ frame145.coimaMax ∧ frame147.coimaMin ≤ frame147.coimaMax ∧
    frame148.coimaMin ≤ frame148.coimaMax := by
  decide

/-- Art. 83 b) borrowed from by staff (art. 141) and lending in general (art. 147) have the same coima frame and the
same two-year ceiling; art. 147 adds loss of the sum lent. -/
theorem emprestimo_141_147_mesma_coima :
    frame141.coimaMin = frame147.coimaMin ∧ frame141.coimaMax = frame147.coimaMax ∧
    frame141.acessoriaMax = frame147.acessoriaMax ∧ frame141.perdaQuantiaMutuada = false ∧
    frame147.perdaQuantiaMutuada = true := by
  decide

/-- Art. 140 (art. 83 a), d)) does not expressly punish negligence, so a negligent violation is not punishable by this
article, while attempt is. Art. 141 and 142 do punish both. -/
theorem negligencia_140_vs_141 :
    frame140.punivel true false = true ∧ frame140.punivel false true = false ∧
    frame141.punivel true true = true := by
  decide

/-- Art. 148 has no attempt clause: an attempt to disturb the game is not expressly punishable. -/
theorem tentativa_148 : frame148.punivel true false = false := by decide

/-- A sanction below the minimum coima is never admissible under any frame. -/
theorem coima_abaixo_minimo (f : Frame) (c : Nat) (k : Acessoria) (d : Span) (h : c < f.coimaMin) :
    ¬ f.sancaoOk c k d := by
  unfold Frame.sancaoOk; omega

/-! ## Cap. XI: games akin to games of chance -/

/-- Themes of games of chance that art. 161 n.º 3 forbids akin games to develop. -/
inductive TemaJogoAzar where
  | poquer | frutos | campainhas | roleta | dados | bingo | lotariaNumeros | lotariaInstantanea
  | totobola | totoloto
  deriving DecidableEq, Repr

/-- Costs the player may bear in an excepted contest (art. 161 n.º 2). -/
inductive Custo where
  /-- normal cost of postal or telecommunications public services; `semValorAcrescentado` = no added value -/
  | correiosTelecom (semValorAcrescentado : Bool)
  /-- cost of the newspaper/magazine promoted: proven periodic publication since
  `publicadoDesde`, measured on `dia` -/
  | jornalRevista (publicadoDesde dia : Date)
  /-- cost of acquiring the products or services being promoted -/
  | produtosServicosPromovidos
  /-- any other cost to the player -/
  | outro
  deriving DecidableEq, Repr

/-- An akin game or other form of game under art. 159, as seen by art. 161. -/
structure JogoAfim where
  /-- run by an entity with profit aims -/
  fimLucrativo : Bool
  /-- contest of knowledge, pastime or other, organised by a newspaper, magazine, radio or television station -/
  organizadoPorMedia : Bool
  /-- publicity contest promoting goods or services -/
  concursoPublicitario : Bool
  custos : List Custo
  temas : List TemaJogoAzar
  premioEmDinheiroOuFichas : Bool

/-- Source: DL 422/1989 [corpo] art. 161 n.º 1 (vigor 1990-01-01). The exception of n.º 1: a media-organised contest or a
publicity contest. -/
def concursoExcepcionado (j : JogoAfim) : Bool := j.organizadoPorMedia || j.concursoPublicitario

/-- Source: DL 422/1989 [corpo] art. 161 n.º 2 (vigor 1990-01-01). A cost to the player is allowed only if it is the
normal postal/telecom cost without added value, the cost of a newspaper or magazine with proven periodic publication for
more than a year, or the cost of the promoted products or services. -/
def custoPermitido : Custo → Bool
  | .correiosTelecom sva => sva
  | .jornalRevista desde dia => decide (Law.Prazos.addMonths desde 12 < dia)
  | .produtosServicosPromovidos => true
  | .outro => false

/-- Source: DL 422/1989 [corpo] art. 161 n.º 1 (vigor 1990-01-01). Exploration by a profit-making entity is allowed
only for the excepted contests. -/
def n1Ok (j : JogoAfim) : Bool := !j.fimLucrativo || concursoExcepcionado j

/-- Source: DL 422/1989 [corpo] art. 161 n.º 2 (vigor 1990-01-01). Every cost borne by the player in an excepted contest
is a permitted one. -/
def n2Ok (j : JogoAfim) : Bool := !concursoExcepcionado j || j.custos.all custoPermitido

/-- Source: DL 422/1989 [corpo] art. 161 n.º 3 (vigor 1990-01-01). No characteristic theme of games of chance and no
prize replaced by money or chips. -/
def n3Ok (j : JogoAfim) : Bool := j.temas.isEmpty && !j.premioEmDinheiroOuFichas

/-- Source: DL 422/1989 [corpo] art. 161 n.º 1 a 3 (vigor 1990-01-01). The game complies with art. 161. -/
def art161Ok (j : JogoAfim) : Bool := n1Ok j && n2Ok j && n3Ok j

/-- A for-profit game that is neither media-organised nor a publicity contest never complies. -/
theorem lucrativo_sem_excepcao_proibido (j : JogoAfim) (h1 : j.fimLucrativo = true)
    (h2 : j.organizadoPorMedia = false) (h3 : j.concursoPublicitario = false) : art161Ok j = false := by
  simp [art161Ok, n1Ok, concursoExcepcionado, h1, h2, h3]

/-- On the day the first year of periodic publication ends the cost is not permitted yet (the text
requires "mais de um ano"); the next day it is. -/
theorem jornal_um_ano_nao_chega :
    custoPermitido (.jornalRevista ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩) = false ∧
      custoPermitido (.jornalRevista ⟨2025, 1, 10⟩ ⟨2026, 1, 11⟩) = true := by decide

/-- Source: DL 422/1989 [corpo] art. 163 n.º 1 (vigor 2021-07-28). A violation of arts. 160 to 162 is a contraordenação
económica grave (sanctioned under the RJCE). -/
def contraordenacaoGrave163 (viola160 viola161 viola162 : Bool) : Bool := viola160 || viola161 || viola162

/-- Source: DL 422/1989 [corpo] art. 163 n.º 3 (vigor 2021-07-28). Apparatus, utensils and sums obtained may be seized
as an accessory sanction, if the RJCE preconditions hold. -/
def apreensaoPossivel (viola160 viola161 viola162 pressupostosRJCE : Bool) : Bool :=
  contraordenacaoGrave163 viola160 viola161 viola162 && pressupostosRJCE

/-- Source: DL 422/1989 [corpo] art. 163 n.º 4 (vigor 2021-07-28). Interdição of activities in the establishments where
the akin games were promoted: only for a contraordenação under n.º 1, and for at most six months. -/
def interdicaoActividadesOk (viola160 viola161 viola162 : Bool) (meses : Nat) : Prop :=
  contraordenacaoGrave163 viola160 viola161 viola162 = true ∧ meses ≤ 6

/-- Without a violation of arts. 160-162 neither seizure nor interdiction is available. -/
theorem sem_violacao_sem_acessoria (p : Bool) (m : Nat) :
    apreensaoPossivel false false false p = false ∧ ¬ interdicaoActividadesOk false false false m := by
  simp [apreensaoPossivel, contraordenacaoGrave163, interdicaoActividadesOk]

/-- Source: DL 422/1989 [corpo] art. 164-A (vigor 2018-12-02). Share of the proceeds of Cap. XI coimas to the
instructing entity: 60 %, exactly, in units of 10⁻⁵ of the currency unit. -/
def parteInstrutora (total : Cents) : Int := scaled total 60000

/-- Source: DL 422/1989 [corpo] art. 164-A (vigor 2018-12-02). Share to the entity that issued the autuação: 40 %. -/
def parteAutuante (total : Cents) : Int := scaled total 40000

/-- The two shares add up to the whole proceeds (no remainder, no gap). -/
theorem partilha_completa (total : Cents) :
    parteInstrutora total + parteAutuante total = scaled total 100000 := by
  unfold parteInstrutora parteAutuante scaled; omega

/-- The instructing entity always receives at least as much as the issuing entity when proceeds are non-negative. -/
theorem instrutora_ge_autuante (total : Cents) (h : 0 ≤ total) : parteAutuante total ≤ parteInstrutora total := by
  have h' : (0 : Int) ≤ total := h
  unfold parteInstrutora parteAutuante scaled; omega

end Law.Acts.DL_422_1989.P012
