# Hello Cloud — AWS 웹 서비스 미션

Amazon Linux 2023 EC2 한 대에 Nginx를 설치했습니다. 배포 코드는 [setup.sh](setup.sh) 59줄이며, 간단한 웹페이지와 `/health`만 제공합니다.

**배포·외부 접속 검증은 완료했습니다. 서버는 종료했으며, 자원 정리는 VPC와 그 기본 구성 요소가 남아 미완료입니다. 사용자가 추가 권한 변경 없이 현재 상태로 마무리하도록 지시했습니다.**

## 실제 수행 결과

| 항목 | 확인 결과 |
| --- | --- |
| 리전 / 인스턴스 | 서울 `ap-northeast-2` / `t3.micro` 1대 |
| 운영체제 / 저장공간 | Amazon Linux 2023 x86_64 / gp3 8GiB |
| SSH | Mac에서 `ec2-user`로 접속 성공 |
| 웹 서버 | Nginx `active`, 자동 시작 `enabled`, 설정 검사 성공 |
| 내부 HTTP | `http://localhost/` 및 `/health` 모두 200 |
| 인터넷 아웃바운드 | EC2에서 `https://example.com` 요청 성공, HTTP/2 200 |
| 외부 검증 방식 | **B — GET /health** |
| 검증 URL | **http://43.201.104.213/health** |
| 외부 검증 시각 | **2026-12-25 00:36:26 KST** (응답 Date 기준) |
| 외부 응답 | **HTTP/1.1 200 OK**, 본문 **OK** |
| 자원 정리 | EC2·EBS·IGW 등 삭제 완료 / **VPC 및 그 기본 자원 미삭제** — [정리 체크리스트](docs/cleanup-checklist.md) 참조 |

검증 당시 URL이며 현재 서버는 종료돼 있습니다. 실습 종료 후에도 접속 가능한 주소로 제출하는 것은 아닙니다.

실제 실행 로그: [내부 검증](docs/verification-internal.txt), [Mac 외부 검증](docs/verification-external.txt).

아래 이미지는 **Mac에서 실행한 외부 curl 로그를 뷰어로 열어 캡처한 화면**입니다. URL, 응답 시각, HTTP 상태와 본문을 확인할 수 있습니다.

![외부 GET /health 실제 결과](docs/screenshots/external-health.jpg)

## 제출 결과물

- [아키텍처 다이어그램](docs/architecture.png)
- 이 README의 방식 B 접속 정보와 위 결과 스크린샷
- [트러블슈팅 보고서](docs/troubleshooting.md): 실제 한글 중복 인코딩 문제의 분석·복구
- [리소스 정리 체크리스트](docs/cleanup-checklist.md)

![검증 당시 AWS 구성](docs/architecture.png)

## 네트워크와 접근 제어

외부 요청은 퍼블릭 IPv4와 Internet Gateway를 거쳐 Public Subnet의 EC2에 도달합니다. Subnet에 연결한 Route Table에는 `0.0.0.0/0 → IGW` 경로가 있습니다.

| 보안 그룹 방향 | 포트 / 허용 범위 |
| --- | --- |
| 인바운드 HTTP | TCP 80 / `0.0.0.0/0` |
| 인바운드 SSH | TCP 22 / 학습자 공인 IP `121.135.181.35/32` |
| 아웃바운드 | 기본 전체 허용 |

전체 포트를 인터넷에 여는 인바운드 규칙은 만들지 않았습니다. SSH 소스는 네트워크 변경 시 실제 공인 IP의 `/32`로 갱신해야 합니다.

실습 콘솔은 별도 IAM 사용자 `cloud-student`로 사용했습니다. 직접 연결한 정책은 [HelloCloudLab](iam-policy.json)과 본인 암호 변경용 `IAMUserChangePassword`입니다. `AdministratorAccess`는 부여하지 않았습니다. 최종 정책은 정리 과정에서 사용자 승인한 `DescribeDhcpOptions`, `DescribeNatGateways`, `DescribeVpcPeeringConnections` 조회 작업을 추가한 버전입니다. 실습 정책은 EC2/VPC 작업과 서울 리전으로 제한하고, 인스턴스는 micro급·gp3 10GiB 이하로 제한했습니다. 종료·볼륨 삭제는 `Project=hello-cloud` 태그가 있어야 허용됩니다. 네트워크 생성·연결 작업의 리소스 범위는 `*`이며, 특정 VPC 하나로 제한한 정책은 아닙니다. S3/RDS 등 다른 서비스 권한은 없습니다.

실제 생성·SSH·HTTP·아웃바운드 동작을 확인했습니다. 일부 콘솔 조회 권한 오류는 남았고, VPC 삭제는 `DescribeVpnGateways` 거부로 완료하지 못했습니다. 자세한 내용은 트러블슈팅 보고서에 기록했습니다.

## 재현 방법

서울 리전에서 VPC `10.0.0.0/16`, Public Subnet `10.0.1.0/24`, IGW와 위 기본 경로를 구성합니다. 위 보안 그룹을 연결하고 EC2를 다음과 같이 만듭니다.

- Amazon Linux 2023 x86_64, `t3.micro`, gp3 8GiB, 루트 볼륨 종료 시 삭제
- 퍼블릭 IPv4 자동 할당, CPU 크레딧 Standard
- 인스턴스·볼륨에 `Project=hello-cloud` 태그
- SSH 키페어 연결, IAM 인스턴스 프로필 없음
- 사용자 데이터는 비워 두고 아래 SSH 방식으로 배포

Mac에서 프로젝트 폴더로 이동한 뒤 실행합니다. IP와 키 경로는 새로 만든 서버에 맞게 바꿉니다.

```bash
KEY="$HOME/Downloads/hello-cloud-key2.pem"
PUBLIC_IP="43.201.104.213"
chmod 400 "$KEY"
ssh -i "$KEY" "ec2-user@$PUBLIC_IP" 'sudo bash -s' < setup.sh
ssh -i "$KEY" "ec2-user@$PUBLIC_IP"
```

실행 중인 EC2에서 다음을 확인합니다.

```bash
sudo systemctl is-active nginx
sudo systemctl is-enabled nginx
sudo nginx -t
curl -i http://localhost/
curl -i http://localhost/health
curl -I https://example.com
```

EC2의 SSH 세션을 나온 뒤 Mac에서 외부 접속을 확인합니다.

```bash
curl -i --connect-timeout 5 --max-time 15 http://43.201.104.213/health
```

개인키 `.pem`은 제출하거나 Git에 올리지 않습니다. 기존 서버를 삭제하면 위 IP는 더 이상 이 프로젝트의 접속 주소가 아닙니다.

## 검증 당시 리소스

| 항목 | 실제 ID / 설정 |
| --- | --- |
| EC2 | `i-0c5a3fe07c741e80a` / `hello-cloud-server`, 시작 2026-12-25 00:23:01 KST |
| 퍼블릭 / 사설 IPv4 | `43.201.104.213` / `10.0.1.53` |
| AMI | `ami-0cf9372f49658108b` / Amazon Linux 2023 |
| EBS | `vol-032d391d788ba9af3`, gp3 8GiB, 종료 시 삭제 예 |
| VPC | `vpc-09abc77d7372f4d05` / `hello-cloud-vpc` |
| Subnet | `subnet-0094e45e98f10164a` / `hello-cloud-public`, `ap-northeast-2a` |
| Internet Gateway | `igw-025864089e173387f` / `hello-cloud-igw` |
| 사용자 지정 Route Table | `rtb-04c442da77c0975bf` / `hello-cloud-public-rt` |
| Security Group | `sg-06128b92b4509a4ff` / `hello-cloud-sg` |
| 키페어 | 연결: `hello-cloud-key2`, 생성 후 미사용: `hello-cloud-key` |
| Elastic IP | 생성하지 않음. 위 주소는 자동 할당 퍼블릭 IPv4 |
| NAT / ELB / RDS | 이번 실습에서 생성하지 않음 |

키페어는 생성 과정에서 2개가 만들어졌으며 실제 인스턴스에는 `hello-cloud-key2` 하나만 연결했습니다. 정리 대상에 둘 다 포함했습니다. VPC 생성 시 자동 생성된 Main Route Table·기본 ACL·기본 SG도 정리표에 기록했습니다.

## 설명할 핵심 개념

- VPC는 격리된 네트워크이고 Subnet은 그 주소 범위를 나눈 구역입니다.
- Route Table은 목적지별 경로를 정하고 IGW는 VPC와 인터넷을 연결합니다. IPv4 통신에는 EC2의 퍼블릭 IP도 필요합니다.
- Security Group은 서버의 네트워크 통신을, IAM은 AWS 리소스를 조작하는 사용자의 권한을 제한합니다.
- EC2를 중지해도 EBS 등이 남으므로, 실습 종료 후 종료·삭제 여부를 확인해야 합니다. 실제 사용 요금과 무료 적용은 Billing 내역으로 확인합니다.

HTTPS와 Docker 보너스는 적용하지 않았습니다. 과제 제출·채점은 하지 않았으며, VPC 삭제가 남아 있어 미션 전체 완료로 표시하지 않습니다.
