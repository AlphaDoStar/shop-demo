# 쇼핑몰 DB

데이터베이스 기말 프로젝트입니다. 쇼핑몰 도메인의 PostgreSQL 스키마와 질의 Q1~Q4, 그리고 그 질의를 웹에서 실행하는 검색·관리 화면으로 이루어져 있습니다.

## 필요한 것

- PostgreSQL 16 (사용자 `postgres`, 비밀번호 `postgres`, `localhost`. 다르면 `config/dev.exs`를 고쳐 주세요)
- Elixir 1.19 이상, Erlang/OTP 25 이상

## 실행

```sh
mix setup                                   # 의존성 설치, shop_dev DB 생성
psql -d shop_dev -f priv/sql/init.sql       # 스키마와 예시 데이터 (다시 실행하면 처음 상태로 돌아갑니다)
mix phx.server                              # http://localhost:4000
```

## 구성

```
priv/sql/
  init.sql          DB를 비우고 schema → seed 순서로 다시 만듦
  schema/           01 회원, 02 카탈로그, 03 주문·결제·배송·찜
  seed/             예시 데이터
  queries/          Q1~Q4 (화면과 demo.sql이 같은 파일을 사용)
  actions/          관리 화면의 쓰기 (가입, 탈퇴, 주문, 결제 승인, 발송 등)
  panel/            관리 화면의 목록
  demo.sql          질의를 예시 값으로 실행

lib/shop.ex         SQL 파일 하나를 함수 하나로 감싼 모듈. 웹은 이 모듈만 호출
lib/shop_web/       검색 화면(컨트롤러)과 관리 화면(LiveView)
```

업무 규칙은 DB의 제약 조건과 함수가 보장합니다. 규칙을 위반하는 요청이 들어오면 화면은 해당 요청을 거부한 제약 조건의 이름과 의미를 함께 보여 줍니다(예: `재고가 부족합니다. (stock_insufficient)`).
