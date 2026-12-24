# 트러블슈팅 보고서

## 실제 AWS 사례 — 한글 웹페이지 깨짐

대상: `i-0c5a3fe07c741e80a` / 서울 / Amazon Linux 2023. 확인·복구: 2026-12-25 00:29 KST 무렵.

| 단계 | 실제 기록 |
| --- | --- |
| 증상 | 사용자 데이터로 설치한 Nginx는 HTTP 200을 반환했지만, `/`의 한글이 `ê°…` 같은 문자로 깨졌습니다. `/health`는 영문 `OK`여서 정상처럼 보였습니다. |
| 가설 | 업로드 과정에서 UTF-8 문자열이 다른 문자 인코딩으로 해석된 뒤 다시 UTF-8로 저장됐을 가능성을 의심했습니다. HTTP 상태 코드만으로 본문 정상 여부를 판단할 수 없었습니다. |
| 검증 | 배포 전 원본 HTML은 895바이트였고 서버의 초기 HTML은 1,012바이트였습니다. 초기 응답을 UTF-8로 읽고 Latin-1 바이트로 되돌린 뒤 UTF-8로 다시 읽으면 원본 HTML과 정확히 일치했습니다. 원본과 중복 인코딩된 내용의 관계를 바이트 단위로 확인했습니다. |
| 조치 | 로컬 UTF-8 원본 `setup.sh`를 SSH 표준 입력으로 전송해 `sudo bash -s`로 다시 실행했습니다. Nginx 설정 검사와 재시작을 완료했습니다. |
| 결과 | 재배포 종료 코드 0. 외부 `/` 응답은 895바이트로 원본과 정확히 일치했고 HTTP 200이었습니다. `/health`도 HTTP 200, 본문 `OK`였습니다. 이후 별도의 Mac 외부 요청에서도 200 OK를 확인했습니다. |
| 재발 방지 | README의 배포 방식을 SSH 표준 입력 전송으로 정리했습니다. 응답 코드뿐 아니라 한글 본문과 원본 바이트 일치 여부도 확인합니다. |

업로드 경로에서 중복 인코딩이 생긴 것은 확인했지만, 특정 AWS 구성 요소에 원인을 단정하지 않았습니다.

실제 사용한 복구 명령:

```bash
ssh -i "$HOME/Downloads/hello-cloud-key2.pem" ec2-user@43.201.104.213 'sudo bash -s' < setup.sh
```

근거: [수정 전 내부 응답](verification-internal-initial.txt), [재배포 로그](ssh-deployment.txt), [바이트 비교 결과](encoding-verification.json), [수정 후 내부 검증](verification-internal.txt), [최종 외부 검증](verification-external.txt).

## 정리 단계의 IAM 조회 오류

| 단계 | 실제 기록 |
| --- | --- |
| 증상 | IGW 분리 확인창에서 `DescribeNatGateways` 조회가 거부돼 입력란과 분리 버튼이 비활성화됐습니다. |
| 가설 | 분리·삭제 API 권한은 있으나 콘솔의 사전 종속성 검사에 필요한 조회 권한이 빠졌다고 판단했습니다. |
| 검증 | 콘솔의 실제 거부 메시지와 현재 정책 작업 목록을 비교했습니다. |
| 조치 | 사용자 승인 후 관리자 계정에서 정책에 서울 리전의 `DescribeNatGateways`, `DescribeDhcpOptions` 두 조회 작업만 추가했습니다. 실제 저장 정책이 수정안과 일치함을 확인했습니다. |
| 결과 | 실습 계정으로 재로그인 후 IGW Detached 및 삭제 성공 알림을 확인했습니다. |
| 재발 방지 | API의 생성·삭제 작업뿐 아니라 사용하는 콘솔의 사전 검사 조회 권한도 배포·정리 계획에 포함합니다. |

VPC 삭제의 종속성 검사에서는 `DescribeVpcPeeringConnections`가 거부돼, 사용자 승인 후 해당 조회 작업 한 개를 추가했습니다. 그 다음 검사에서 `DescribeVpnGateways`가 거부됐습니다. **VPN 조회는 추가하지 않았으며 VPC 삭제는 미완료입니다.** 사용자가 추가 변경 없이 현재 상태로 마무리하도록 선택했습니다.

관리자 계정은 실습 정책 수정에 사용했고, 실제 인프라 생성·운영·삭제 작업은 `cloud-student`로 진행했습니다. 실제 완료·중단 기록은 [정리 증빙](cleanup-evidence.json)과 [체크리스트](cleanup-checklist.md)에 남겼습니다.

## 남은 부가 조회 오류

- `DescribeAccountAttributes`, `DescribeCarrierGateways` 등 일부 부가 정보 조회 오류가 남았습니다. 조회 실패를 자원 부재의 증거로 사용하지 않습니다.
- EC2 생성 화면의 `GetSecurityGroupsForVpc` 유효성 검사 오류는 권한을 추가해 해소하지 않았습니다. 목록에서 VPC·SG ID가 일치하는 보안 그룹을 선택했고 인스턴스 시작 후 실제 SG와 인바운드 규칙을 확인했습니다.
- Compute Optimizer 및 Billing 등 다른 서비스의 위젯 조회도 실습 정책에 포함하지 않았습니다.
- `nginx -t`의 `types_hash` 경고는 비치명적이었고 설정 검사는 성공했습니다.

## 로컬 사전 검증

Mac의 임시 Nginx에서는 시작 전 `/health`가 `Connection refused`였고, 같은 설정으로 시작한 뒤 200과 `OK`를 반환했습니다. 테스트 서버는 종료했습니다. 이는 로컬 사례이며 AWS 보안 그룹 장애를 재현한 결과는 아닙니다. [로컬 검증 기록](local-validation.md).
