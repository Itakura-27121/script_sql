--*************************************************************
--****** オブジェクト : ビュー [aspit].[VS_仕入伝票ヘッダDL集計]
--****** 更新履歴 　　: 2008/06/21 新規作成 by 大庭
--****** 更新履歴 　　: 2008/07/24 自社仕入先90000～99999、9で始まる業態CDの店舗を対象外とする by 大庭
--****** 更新履歴 　　: 2008/08/12 自社仕入先CDでの対象外判定不具合を修正 by 安倍
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_仕入伝票ヘッダDL集計') and sysstat & 0xf = 2)
	drop view VS_仕入伝票ヘッダDL集計
GO

CREATE VIEW VS_仕入伝票ヘッダDL集計

AS

select
	S_仕入伝票HF.企業CD as 企業CD
	, '' as 行No
	, right(S_仕入伝票HF.精算仕入日, 8) as 元帳日付
	, case when (M_企業仕入先.自社仕入先CD is not null and M_企業仕入先.自社仕入先CD <> '') then
			M_企業仕入先.自社仕入先CD else convert(varchar, S_仕入伝票HF.仕入先CD) end as 外部取引先コード
	, '' as 取引先
	, '' as 取引先名
	, '' as 外部伝票No
	,  M_科目.科目名称 as 行摘要

-- 借方項目 Start ただし、伝票区分が返品の場合は貸方情報がセットされる
	, case when S_仕入伝票HF.伝票区分 = 0 then S_仕入伝票HF.店舗CD else 10001 end as 借方外部部門コード
	, case when S_仕入伝票HF.伝票区分 = 0 then S_仕入伝票HF.科目CD 
	    else case when left(S_仕入伝票HF.科目CD, 1) < 6 then 3100 else 3200 end
	  end as 借方外部科目コード
	, '' as 借方ビジネスユニット
	, '' as 借方ビジネスユニット名
	, '' as 借方主科目
	, '' as 借方補助科目
	, '' as 借方勘定科目名
	, '' as 借方元帳クラス
	, '' as 借方元帳クラス名
	, S_仕入伝票HF.伝票外税対象金額 as 借方課税対象額
	, case when S_仕入伝票HF.伝票区分 = 0 then '098' else '' end as 借方税率
	, '' as 借方税目
	, 0  as 借方税額
	, S_仕入伝票HF.伝票外税対象金額 as 借方総額
	, case when S_仕入伝票HF.伝票区分 = 0 then
		-- 科目コードの下2桁が"00"でなければ"X"
		case when right('0' + convert(varchar, S_仕入伝票HF.科目CD), 2) = '00' then '' else 'X' end
	  else '' end as 借方原価区分タイプ
	, case when S_仕入伝票HF.伝票区分 = 0 then
		case when right('0' + convert(varchar, S_仕入伝票HF.科目CD), 2) <> '00' then
			-- 科目コードの下2桁が"00"でなければ、下2桁の値
			right('0' + convert(varchar, S_仕入伝票HF.科目CD), 2)
		else '' end
	  else '' end as 借方原価区分コード
	, '' as 借方原価区分名
-- 借方項目 End

-- 貸方項目 Start ただし、伝票区分が返品の場合は借方情報がセットされる
	, case when S_仕入伝票HF.伝票区分 = 1 then S_仕入伝票HF.店舗CD else 10001 end as 貸方外部部門コード
	, case when S_仕入伝票HF.伝票区分 = 1 then S_仕入伝票HF.科目CD
		-- 科目コードの先頭1桁が「5以下」ならば"3100"、「6以上」ならば"3200"
		else case when left(S_仕入伝票HF.科目CD, 1) < 6 then 3100 else 3200 end
	  end as 貸方外部科目コード
	, '' as 貸方ビジネスユニット
	, '' as 貸方ビジネスユニット名
	, '' as 貸方主科目
	, '' as 貸方補助科目
	, '' as 貸方勘定科目名
	, '' as 貸方元帳クラス
	, '' as 貸方元帳クラス名
	, S_仕入伝票HF.伝票外税対象金額 as 貸方課税対象額
	, case when S_仕入伝票HF.伝票区分 = 1 then '098' else '' end as 貸方税率
	, '' as 貸方税目
	, 0  as 貸方税額
	, S_仕入伝票HF.伝票外税対象金額 as 貸方総額
	, case when S_仕入伝票HF.伝票区分 = 1 then
		case when right('0' + convert(varchar, S_仕入伝票HF.科目CD), 2) = '00' then '' else 'X' end
	  else '' end as 貸方原価区分タイプ
	, case when S_仕入伝票HF.伝票区分 = 1 then
		case when right('0' + convert(varchar, S_仕入伝票HF.科目CD), 2) <> '00' then
			right('0' + convert(varchar, S_仕入伝票HF.科目CD), 2)
		else '' end
	  else '' end as 貸方原価区分コード
	, '' as 貸方原価区分名
-- 貸方項目 End

	, '' 債権管理
	, '' 債務管理
	, '' 決済予定日
	, '' 伝票タイプ
	, '' 伝票No
	, '' バッチNo
from
	S_仕入伝票HF
left join M_企業仕入先 on
	S_仕入伝票HF.企業CD = M_企業仕入先.企業CD
	and S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD
left join M_科目 on
	S_仕入伝票HF.企業CD = M_科目.企業CD
	and S_仕入伝票HF.科目CD = M_科目.科目CD
left join M_店舗 on 
	S_仕入伝票HF.企業CD =M_店舗.企業CD
	and S_仕入伝票HF.店舗CD =M_店舗.店舗CD
		
where
	len(S_仕入伝票HF.科目CD) = 4
-- chg-sta 2008/08/12
--	and not 自社仕入先CD between '90000' and '99999'
	and not right('00000000' + 自社仕入先CD, 8) between '00090000' and '00099999'
-- chg-end 2008/08/12
	and S_仕入伝票HF.支払区分=0
	and S_仕入伝票HF.伝票区分<>2
	and left(M_店舗.業態CD,1)<>9


GO


