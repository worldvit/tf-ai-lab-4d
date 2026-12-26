# tf-ai-lab-4d

생성형 AI와 Terraform으로 AWS 인프라를 만드는 4일 과정(하루 6교시) 실습 저장소다. **Use this template**으로 자기 GitHub에 복제한 뒤, 작업용 EC2에서 `~/tf-lab`으로 내려받는다.

```bash
git clone https://github.com/<내아이디>/tf-ai-lab-4d.git ~/tf-lab
```

| 위치 | 내용 |
|---|---|
| `dayN/labN/` | 실습 폴더. `versions.tf`만 있고 나머지는 AI와 함께 작성한다 |
| `dayN/solution/` | 일차별 참고 코드 |
| `day4/solution/lab1-secure/` | 검사 결과를 반영한 코드와 검사 설정 |
| `extra/3tier/` | 추가실습(3 Tier HTTPS) 작업 폴더. `versions.tf`와 예외 지침 `CLAUDE.md` |
| `extra/solution/3tier/` | 추가실습 참고 코드 |
| `workstation/user-data.sh` | 작업용 EC2 사용자 데이터 (비밀번호 줄을 수정해 사용) |
| `CLAUDE.md` | 에이전트 지침 파일 |
| `prompts/log.md` | 프롬프트·검증 기록 |

## 지킬 것
- 액세스 키·비밀번호·계정 ID·상태 파일을 저장소에 올리거나 AI에 붙여 넣지 않는다.
- 수정한 `workstation/user-data.sh`(비밀번호 포함)는 커밋하지 않는다.
- AI가 작성한 코드는 초안이다. `fmt → validate → plan`으로 확인한다.
