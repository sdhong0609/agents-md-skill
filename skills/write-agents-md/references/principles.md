# AGENTS.md 작성 원칙

## 판단 기준

AGENTS.md에 넣을 수 있는 내용은 아래 질문을 통과해야 한다.

- 에이전트가 코드/README/설정 파일만 읽어서는 알기 어려운가?
- 이 지침이 실제 명령 선택, 수정 범위, 검증 방식, 위험 회피를 바꾸는가?
- 오래되어도 위험하지 않거나, 자주 갱신될 책임자가 명확한가?
- 사람용 소개가 아니라 에이전트 작업 실패를 줄이는 내용인가?

## 넣을 것

- 필수 도구와 대체 금지 규칙
  - 예: `pnpm`만 사용, `npm install` 금지
  - 예: Python은 `uv`로 실행
- 검증 명령과 순서
  - 예: `pnpm lint`, `pnpm test`, `pnpm typecheck`
  - 예: 특정 테스트는 `--no-cache` 필수
- 반복 실수 방지
  - 예: mock은 중앙 handler에만 추가
  - 예: auth 로직은 기존 middleware를 통과해야 함
- 레거시/운영 지뢰
  - 예: `legacy/`는 deprecated지만 production import가 있어 삭제 금지
  - 예: Web 배포와 앱 배포 시차 때문에 bridge fallback 필요
- 보안/성능/UX 가드레일
  - 예: secret 로그 금지
  - 예: 대량 렌더링 경로에서 N+1 query 금지
  - 예: 모바일 화면에서 텍스트 overlap 확인
- PR/commit 전 필수 체크
  - 예: staged-only 커밋
  - 예: PR 제목/본문 형식

## 뺄 것

- 폴더 구조 나열
- 기술 스택 목록
- README와 같은 설치/소개 내용
- 코드에서 즉시 확인 가능한 import/path 설명
- 장황한 아키텍처 배경
- 일반적인 좋은 개발 습관
- “언젠가 쓸 수 있는” speculative rule

## 추천 구조

작은 repo:

```markdown
# AGENTS.md

## 작업 원칙
- ...

## 필수 명령
- ...

## 조심할 지점
- ...

## 완료 전 확인
- ...
```

큰 repo/monorepo:

```markdown
# root AGENTS.md

## Routing
- web 작업은 `packages/web/AGENTS.md` 우선
- api 작업은 `packages/api/AGENTS.md` 우선

## Workspace Rules
- package manager: pnpm workspace
- root에서는 전체 검증 명령만 실행
```

하위 패키지:

```markdown
# packages/web/AGENTS.md

## Web Rules
- `pnpm --filter web test` 사용
- 접근성/모바일 viewport 확인
- 특정 legacy wrapper 삭제 금지
```

## 나쁜 패턴

```markdown
## Project Structure
- src/components: UI components
- src/hooks: React hooks
- src/utils: utility functions

## Tech Stack
- React
- TypeScript
- Tailwind
```

문제:

- 에이전트가 파일 목록과 package config로 바로 찾을 수 있다.
- 오래되면 틀린 앵커가 된다.
- 중요한 금지 규칙을 중간에 묻어버린다.

## 좋은 패턴

```markdown
## 필수 명령
- 의존성 설치는 `pnpm install`만 사용한다. `npm install`은 lockfile을 깨뜨린다.
- UI 변경 후 `pnpm test -- --runInBand`를 실행한다. 병렬 실행은 snapshot fixture를 공유해 flaky하다.

## 조심할 지점
- `src/legacy/bridge.ts`는 deprecated지만 현재 모바일 앱 구버전이 호출한다. 삭제하거나 signature를 바꾸지 않는다.
- 인증 API는 `withAuth` wrapper를 사용한다. 각 route에서 JWT를 직접 검증하지 않는다.
```

장점:

- 코드만 봐서는 알기 어려운 운영 제약이다.
- 에이전트의 실제 선택을 바꾼다.
- 짧고 검증 가능하다.

## 유지보수 규칙

- AGENTS.md에 새 줄을 추가하면, 나중에 코드/스크립트/테스트로 흡수할 수 있는지 같이 본다.
- 반복 실수 때문에 생긴 지침은 임시 지뢰 표식으로 취급한다.
- 근본 원인이 사라지면 해당 줄도 삭제한다.
- 오래된 지침은 없는 것보다 해롭다.
