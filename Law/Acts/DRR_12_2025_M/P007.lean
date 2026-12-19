import Law.Common

/-!
# DRR 12/2025/M — Orgânica da Secretaria Regional das Finanças (Madeira), batch 007

Formalized:
* [decreto] art. 10 n.º 6 — the UGSRF director is equated to direção superior de 2.º grau.
* [decreto] arts. 11–18 n.º 2 and art. 19 n.º 2–3 — the head of each direct-administration service
  (AT-RAM, EOTF, DREM, DRPA, DRI, DRAP, DRAE, IRF, GCPD) is a direção superior de 1.º grau post
  (the GCPD director "equiparado para todos os efeitos legais"); the two GCPD adjunct directors are
  equated to direção intermédia de 1.º grau "apenas para efeitos remuneratórios", so they are not
  posts of the map.
* [decreto] arts. 20 n.º 2 and 21 n.º 2 — the boards of AIM, IP-RAM and IDR, IP-RAM: one president
  (superior 1.º grau) and two vogais (superior 2.º grau) each.
* [decreto] art. 25 — the dotação of direção posts is the content of anexos I, II (n.º 1) and III
  (n.º 2); the annex figures are defined locally with their own `Source:` lines.

Theorems:
* `anexoII_matches_boards`: the posts created by arts. 20 and 21 are exactly anexo II (2 + 4).
* `anexoI_superior1_matches`: the nine 1.º grau heads of arts. 11–19 are exactly the 9 posts of
  anexo I.
* `named_superior2_count`: arts. 10–21 name exactly one direct-administration 2.º grau post (the
  UGSRF director), while anexo I and anexo III each list one.

Notes (not findings):
* The UGSRF belongs to the GSRF ([decreto] art. 9 n.º 1, read in the DB), so its director is the
  2.º grau post of anexo III. The 2.º grau post of anexo I (vigor 2026-03-10, an amended version)
  is not named by any article of this batch; it may be named elsewhere in the act or its
  amendments, so this is recorded only as a note.
* Missions, attributions, substitution of the UGSRF director (art. 10 n.º 7) and the inherent
  management-authority role of the IDR board (art. 21 n.º 3) carry no decidable condition and are
  left out; the articles are counted through their head-grade rule.
-/

namespace Law.Acts.DRR_12_2025_M.P007

/-- Grades of direção posts used by the act. -/
inductive Grade | superior1 | superior2 | intermedia1
  deriving DecidableEq, Repr

/-- Services of the SRF whose head is set in arts. 10–19. -/
inductive DirectService
  | UGSRF | ATRAM | EOTF | DREM | DRPA | DRI | DRAP | DRAE | IRF | GCPD
  deriving DecidableEq, Repr

/-- Source: DRR 12/2025/M [decreto] art. 10 n.º 6 (vigor 1900-01-01). UGSRF director: direção superior de 2.º grau.
    Source: DRR 12/2025/M [decreto] art. 11 n.º 2 (vigor 2026-03-10). AT-RAM: diretor regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 12 n.º 2 (vigor 2026-05-07). EOTF: Diretor Regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 13 n.º 4 (vigor 1900-01-01). DREM: diretor regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 14 n.º 2 (vigor 2025-11-22). DRPA: Diretor Regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 15 n.º 2 (vigor 1900-01-01). DRI: diretor regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 16 n.º 2 (vigor 1900-01-01). DRAP: diretor regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 17 n.º 2 (vigor 1900-01-01). DRAE: diretor regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 18 n.º 2 (vigor 1900-01-01). IRF: inspetor regional, direção superior de 1.º grau.
    Source: DRR 12/2025/M [decreto] art. 19 n.º 3 (vigor 1900-01-01). GCPD director: equated for all legal effects to direção superior de 1.º grau. -/
def headGrade : DirectService → Grade
  | .UGSRF => .superior2
  | _      => .superior1

/-- Source: DRR 12/2025/M [decreto] art. 19 n.º 2 (vigor 1900-01-01). The GCPD director is assisted by two adjunct directors.
    Their equation to direção intermédia de 1.º grau is only for pay (n.º 3), so they are not counted as posts. -/
def gcpdAdjuncts : Nat := 2

/-- The services placed in Subsecção II (arts. 11–19). -/
def subsectionII : List DirectService :=
  [.ATRAM, .EOTF, .DREM, .DRPA, .DRI, .DRAP, .DRAE, .IRF, .GCPD]

/-- Indirect-administration institutes. -/
inductive Institute | AIM | IDR
  deriving DecidableEq, Repr

/-- Source: DRR 12/2025/M [decreto] art. 20 n.º 2 (vigor 1900-01-01). AIM, IP-RAM board: president (superior 1.º grau) and two vogais (superior 2.º grau).
    Source: DRR 12/2025/M [decreto] art. 21 n.º 2 (vigor 1900-01-01). IDR, IP-RAM board: president (superior 1.º grau) and two vogais (superior 2.º grau). -/
def boardPosts : Institute → List Grade
  | _ => [.superior1, .superior2, .superior2]

/-- Number of posts of a given grade in a list. -/
def countGrade (g : Grade) (l : List Grade) : Nat := (l.filter (· == g)).length

/-- A dotação map: number of posts per grade. -/
structure Dotacao where
  superior1 : Nat := 0
  superior2 : Nat := 0
  intermedia1 : Nat := 0
  deriving DecidableEq, Repr

/-- Source: DRR 12/2025/M [anexo] art. Anexo I (vigor 2026-03-10). Direct administration: 9 posts of superior 1.º grau, 1 of superior 2.º grau. -/
def anexoI : Dotacao := { superior1 := 9, superior2 := 1 }

/-- Source: DRR 12/2025/M [anexo2] art. Anexo II (vigor 1900-01-01). Indirect administration: 2 posts of superior 1.º grau, 4 of superior 2.º grau. -/
def anexoII : Dotacao := { superior1 := 2, superior2 := 4 }

/-- Source: DRR 12/2025/M [anexo3] art. Anexo III (vigor 1900-01-01). Services under the GSRF: 1 post of superior 2.º grau, 6 of intermédia 1.º grau. -/
def anexoIII : Dotacao := { superior2 := 1, intermedia1 := 6 }

/-- The three maps of art. 25. -/
inductive Map | direct | indirect | gsrf
  deriving DecidableEq, Repr

/-- Source: DRR 12/2025/M [decreto] art. 25 n.º 1 (vigor 1900-01-01). Dotação of direção superior posts of the SRF direct (anexo I) and indirect (anexo II) administration.
    Source: DRR 12/2025/M [decreto] art. 25 n.º 2 (vigor 1900-01-01). Dotação of the services under the GSRF (anexo III). -/
def dotacao : Map → Dotacao
  | .direct => anexoI
  | .indirect => anexoII
  | .gsrf => anexoIII

/-- Dotação implied by a list of posts. -/
def ofPosts (l : List Grade) : Dotacao :=
  { superior1 := countGrade .superior1 l, superior2 := countGrade .superior2 l,
    intermedia1 := countGrade .intermedia1 l }

/-- Arts. 20 n.º 2 and 21 n.º 2 together create exactly the posts of anexo II. -/
theorem anexoII_matches_boards :
    ofPosts (boardPosts .AIM ++ boardPosts .IDR) = dotacao .indirect := by decide

/-- The heads of the nine services of arts. 11–19 are all 1.º grau and fill anexo I's 9 posts. -/
theorem anexoI_superior1_matches :
    countGrade .superior1 (subsectionII.map headGrade) = (dotacao .direct).superior1 ∧
    countGrade .superior2 (subsectionII.map headGrade) = 0 := by decide

/-- Arts. 10–19 name a single 2.º grau post (the UGSRF director); anexo I and anexo III each
    list one 2.º grau post, so both cannot be that one post. -/
theorem named_superior2_count :
    countGrade .superior2 ((DirectService.UGSRF :: subsectionII).map headGrade) = 1 ∧
    (dotacao .direct).superior2 + (dotacao .gsrf).superior2 = 2 := by decide

end Law.Acts.DRR_12_2025_M.P007
