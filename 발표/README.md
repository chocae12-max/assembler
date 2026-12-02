# x86 Assembly English Typing Trainer (발표용 간단 버전)

**목적:** 키보드로 영문을 입력해 분당 맞은 글자 수(CPM)와 정확도를 측정합니다. MASM, Irvine32, 32비트 x86 프로그램입니다.

| 메뉴 | 기능 |
| --- | --- |
| 1. Word Practice | 영단어 20개 중 중복 없이 7개 연습 |
| 2. Short Sentence Practice | 영문 16개 중 중복 없이 5개 연습 |
| 3. Demo | 고정 문장 `Practice makes perfect.` 한 번만 연습 |
| 4. Exit | 프로그램 종료 |

랜덤 알파벳 생성 모드, 연습 중 `/exit` 명령, 콘솔 확대 안내는 발표에 필요한 핵심 기능을 설명하기 위해 제거했습니다. 메뉴로 돌아가려면 선택한 모드의 모든 라운드를 완료합니다. 단문 시연은 3번 메뉴로 진행하면 됩니다.

## 내가 설명할 핵심 구조 (프로시저 4개)

1. `main`: 메뉴를 표시하고 입력한 번호에 맞는 모드를 호출합니다.
2. `RunMode`: 단어·문장 모드에서는 `RandomRange`로 문제를 뽑고 `usedFlags`로 중복을 방지합니다. 시연 모드에서는 고정 문장을 사용합니다.
3. `PlayRound`: `ReadString`으로 문장을 받으며 시간을 재고, `CMP`·조건 분기로 글자별 정답을 세어 `RoundRecord`에 저장합니다.
4. `ShowFinalSummary`: 기록을 합해 최종 결과표를 보여주고 300 CPM 이상이면 PASS로 판정합니다.

| 값 | 계산식 |
| --- | --- |
| 정확도 | 맞은 글자 × 100 ÷ `max(제시어 길이, 입력 길이)` |
| CPM | 맞은 글자 × 60000 ÷ 입력에 걸린 시간(ms) |

최종 점수는 각 라운드의 맞은 글자 수, 채점 대상 글자 수, 시간(ms)을 각각 **합산한 후** 같은 공식으로 계산합니다. 따라서 초과 입력은 정확도를 떨어뜨리며, 빠르고 길게 정확하게 친 라운드가 최종 CPM에 더 크게 반영됩니다. 나눗셈은 정수로 처리합니다. 맞는 글자는 초록색, 오타·초과 입력은 빨간색, 누락된 글자는 빨간 밑줄로 표시합니다. 대소문자는 구분합니다. 빈 입력도 채점할 수 있습니다.

시간은 첫 글자를 누른 때가 아니라 `ReadString` 호출 **직전부터 Enter로 종료된 직후까지** 측정합니다. 생각한 시간과 Backspace 수정 시간도 포함됩니다. 0ms면 1ms로 처리하고, 자정을 한 번 넘으면 24시간을 더해 계산합니다. 가로 80열 이상의 콘솔을 권장합니다.

## 3~5분 발표 예시

1. 30초: 목적과 세 가지 메뉴 설명.
2. 1분: `main → RunMode → PlayRound → ShowFinalSummary` 순서와 단어·문장 중복 방지 설명.
3. 1분: `CMP`로 맞은 글자를 세고 `MUL`·`DIV`로 정확도와 CPM을 계산하는 부분 설명.
4. 1분: 3번 Demo 선택 → 문장 입력 → 색상 피드백과 최종 표 시연.
5. 30초: 300 CPM PASS 기준 설명 및 질문 대비.

**자주 나올 질문:** 단어가 중복되지 않는 이유는 `usedFlags`에 이미 뽑은 번호를 표시하기 때문입니다. `60000`을 곱하는 이유는 밀리초를 분으로 환산하기 위해서입니다. 초과 입력 때 분모가 늘어나고 정답 글자는 늘지 않아 정확도가 낮아집니다.

## Windows 빌드 및 실행

1. `C:\Irvine\Irvine32.inc`, `C:\Irvine\Irvine32.lib`가 있는지 확인합니다. 다른 경로라면 환경 변수 `IRVINE_DIR`을 지정합니다.
2. ZIP을 `C:\Users\user\Downloads`에 압축 해제하면 `TypingTrainer` 폴더가 나옵니다. 명령 프롬프트에서는 `cd /d C:\Users\user\Downloads\TypingTrainer` 후 `run.bat`, VS Code PowerShell 터미널에서는 `cd C:\Users\user\Downloads\TypingTrainer` 후 `.\run.bat`을 입력합니다.
3. `run.bat`은 매번 새로 빌드한 뒤 실행합니다. Visual Studio 2026에서는 `TypingTrainer.sln`을 열고 **Debug / Win32**로 `Ctrl + F5`를 누릅니다. VS의 exe는 `bin\Debug\TypingTrainer.exe`, `build.bat`의 exe는 프로젝트 폴더에 만들어집니다.

기존 폴더를 교체할 때는 수정한 파일을 먼저 백업하고, 실행 중인 Visual Studio를 닫은 다음 기존 `TypingTrainer` 폴더를 삭제하세요. 새 ZIP을 `Downloads`에 풀고 새 폴더의 `run.bat`을 실행하세요. 이 배포본에는 빌드 성공 여부를 확인하지 못한 exe가 포함되지 않습니다. GitHub에는 압축을 푼 폴더의 `.asm`, `.sln`, `.vcxproj`, `.bat`, `README.md`를 올리고, **실제 실행해 확인한 exe**를 별도로 함께 올리세요.
