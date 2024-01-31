--*************************************************************
--****** オブジェクト : View [M_FDB公開商品]
--****** 更新履歴     : 2010/01/25 新規作成 By M.Iiduka
--******              : 2024/01/22 名称を「VM_FDB公開商品」→「M_FDB公開商品」に変更(DBと揃える) By 村山
--******              : Rev 24.1.31  V2A9-98 食の安心情報サービス　リニューアル（s-1162） by 松尾
--*************************************************************
if exists (select * from sysobjects where id = object_id('M_FDB公開商品') and sysstat & 0xf = 2)
	drop view M_FDB公開商品
GO

CREATE VIEW M_FDB公開商品

AS

SELECT 
	M_全非公開ﾌﾗｸﾞ情報.企業CD,
	M_全非公開ﾌﾗｸﾞ情報.業者CD,
	M_全非公開ﾌﾗｸﾞ情報.メーカーコード,
	M_全非公開ﾌﾗｸﾞ情報.メーカープライベートコード,
	M_全非公開ﾌﾗｸﾞ情報.共通商品コード,
	MIN(M_全非公開ﾌﾗｸﾞ情報.品質非公開ﾌﾗｸﾞ) 品質非公開ﾌﾗｸﾞ,
	MIN(M_全非公開ﾌﾗｸﾞ情報.価格非公開ﾌﾗｸﾞ) 価格非公開ﾌﾗｸﾞ
FROM (
	SELECT 
		M_FDB公開商品設定.仕入先CD,
		M_FDB公開商品設定.企業CD,
		M_FDB公開商品設定.業者CD,
		M_FDB公開商品設定.メーカーコード,
		M_FDB公開商品設定.メーカープライベートコード,
		M_FDB公開商品設定.共通商品コード,
		M_FDB公開商品設定.品質非公開ﾌﾗｸﾞ,
		M_FDB公開商品設定.価格非公開ﾌﾗｸﾞ
	FROM M_FDB公開商品設定 
	WHERE 仕入先CD=0 
	UNION
	SELECT 
		M_FDB企業紐付商品.仕入先CD,
		M_FDB企業紐付商品.企業CD,
		M_FDB企業紐付商品.業者CD,
		M_FDB企業紐付商品.メーカーコード,
		M_FDB企業紐付商品.メーカープライベートコード,
		M_FDB企業紐付商品.共通商品コード,
		CASE WHEN M_FDBﾒｰｶｰ登録商品1.メーカーコード IS NULL THEN ISNULL(M_FDBﾒｰｶｰ登録商品2.品質非公開ﾌﾗｸﾞ,0) ELSE ISNULL(M_FDBﾒｰｶｰ登録商品1.品質非公開ﾌﾗｸﾞ,0) END,
		CASE WHEN M_FDBﾒｰｶｰ登録商品1.メーカーコード IS NULL THEN ISNULL(M_FDBﾒｰｶｰ登録商品2.価格非公開ﾌﾗｸﾞ,0) ELSE ISNULL(M_FDBﾒｰｶｰ登録商品1.価格非公開ﾌﾗｸﾞ,0) END
	FROM (
		SELECT DISTINCT M_FDB企業.* 
		FROM (
			SELECT 業者CD 仕入先CD,企業CD,CASE WHEN FDBFLG=1 THEN 0 ELSE 業者CD END 業者CD,メーカーコード,メーカープライベートコード,共通商品コード FROM M_FDB商品関連
			UNION
			SELECT 仕入先CD,企業CD,業者CD,メーカーコード,メーカープライベートコード,共通商品コード FROM M_FDB公開商品設定 WHERE 仕入先CD<>0
		) M_FDB企業
	) M_FDB企業紐付商品
	LEFT JOIN 
	(
		SELECT * FROM (
			SELECT M_0FDBﾒｰｶｰ登録商品.* FROM (
				SELECT M_0FDBﾒｰｶｰ登録商品.*,M_FDB仕入先.仕入先CD 
				FROM (SELECT 仕入先CD FROM M_仕入先 WHERE FDB使用区分=1) M_FDB仕入先
					,(SELECT 
						0 業者CD,
						ASPITﾒｰｶｰCD,
						メーカーコード,
						メーカープライベートコード,
						共通商品コード,
						品質非公開ﾌﾗｸﾞ,
						価格非公開ﾌﾗｸﾞ 
					 FROM VM_FDBﾒｰｶｰ登録商品 WHERE 指定業者CD=0 AND ASPITﾒｰｶｰCD=0) M_0FDBﾒｰｶｰ登録商品
			) M_0FDBﾒｰｶｰ登録商品
			LEFT JOIN (	SELECT 
							ASPITﾒｰｶｰCD,
							メーカーコード,
							メーカープライベートコード,
							共通商品コード,
							指定業者CD 仕入先CD
						FROM VM_FDBﾒｰｶｰ登録商品 WHERE 指定業者CD<>0 AND ASPITﾒｰｶｰCD=0) M_0FDBﾒｰｶｰ登録商品SUB
			ON M_0FDBﾒｰｶｰ登録商品.ASPITﾒｰｶｰCD=M_0FDBﾒｰｶｰ登録商品SUB.ASPITﾒｰｶｰCD
			AND M_0FDBﾒｰｶｰ登録商品.メーカーコード=M_0FDBﾒｰｶｰ登録商品SUB.メーカーコード
			AND M_0FDBﾒｰｶｰ登録商品.メーカープライベートコード=M_0FDBﾒｰｶｰ登録商品SUB.メーカープライベートコード
			AND M_0FDBﾒｰｶｰ登録商品.共通商品コード=M_0FDBﾒｰｶｰ登録商品SUB.共通商品コード
			AND M_0FDBﾒｰｶｰ登録商品.仕入先CD=M_0FDBﾒｰｶｰ登録商品SUB.仕入先CD
			WHERE M_0FDBﾒｰｶｰ登録商品SUB.メーカーコード IS NULL
			UNION
			SELECT 
				0 業者CD,
				ASPITﾒｰｶｰCD,
				メーカーコード,
				メーカープライベートコード,
				共通商品コード,
				品質非公開ﾌﾗｸﾞ,
				価格非公開ﾌﾗｸﾞ,
				指定業者CD 仕入先CD
			FROM VM_FDBﾒｰｶｰ登録商品 WHERE 指定業者CD<>0 AND ASPITﾒｰｶｰCD=0
		) M_FDBﾒｰｶｰ登録商品ALL
	) M_FDBﾒｰｶｰ登録商品1
	ON  M_FDB企業紐付商品.業者CD = M_FDBﾒｰｶｰ登録商品1.業者CD
	AND M_FDB企業紐付商品.メーカーコード = M_FDBﾒｰｶｰ登録商品1.メーカーコード
	AND M_FDB企業紐付商品.メーカープライベートコード = M_FDBﾒｰｶｰ登録商品1.メーカープライベートコード
	AND M_FDB企業紐付商品.共通商品コード = M_FDBﾒｰｶｰ登録商品1.共通商品コード
	AND M_FDB企業紐付商品.仕入先CD = M_FDBﾒｰｶｰ登録商品1.仕入先CD
	LEFT JOIN 
	(
		SELECT * FROM (
			SELECT M_0FDBﾒｰｶｰ登録商品.* FROM (
				SELECT M_0FDBﾒｰｶｰ登録商品.*,M_FDB仕入先.仕入先CD 
				FROM (SELECT 仕入先CD FROM M_仕入先 WHERE FDB使用区分=1) M_FDB仕入先
					,(SELECT 
						0 業者CD,
						ASPITﾒｰｶｰCD,
						メーカーコード,
						メーカープライベートコード,
						共通商品コード,
						品質非公開ﾌﾗｸﾞ,
						価格非公開ﾌﾗｸﾞ 
					 FROM VM_FDBﾒｰｶｰ登録商品 WHERE 指定業者CD=0 AND ASPITﾒｰｶｰCD<>0) M_0FDBﾒｰｶｰ登録商品
			) M_0FDBﾒｰｶｰ登録商品
			LEFT JOIN (	SELECT 
							ASPITﾒｰｶｰCD,
							メーカーコード,
							メーカープライベートコード,
							共通商品コード,
							指定業者CD 仕入先CD
						FROM VM_FDBﾒｰｶｰ登録商品 WHERE 指定業者CD<>0 AND ASPITﾒｰｶｰCD<>0) M_0FDBﾒｰｶｰ登録商品SUB
			ON M_0FDBﾒｰｶｰ登録商品.ASPITﾒｰｶｰCD=M_0FDBﾒｰｶｰ登録商品SUB.ASPITﾒｰｶｰCD
			AND M_0FDBﾒｰｶｰ登録商品.メーカーコード=M_0FDBﾒｰｶｰ登録商品SUB.メーカーコード
			AND M_0FDBﾒｰｶｰ登録商品.メーカープライベートコード=M_0FDBﾒｰｶｰ登録商品SUB.メーカープライベートコード
			AND M_0FDBﾒｰｶｰ登録商品.共通商品コード=M_0FDBﾒｰｶｰ登録商品SUB.共通商品コード
			AND M_0FDBﾒｰｶｰ登録商品.仕入先CD=M_0FDBﾒｰｶｰ登録商品SUB.仕入先CD
			WHERE M_0FDBﾒｰｶｰ登録商品SUB.メーカーコード IS NULL
			UNION
			SELECT 
				0 業者CD,
				ASPITﾒｰｶｰCD,
				メーカーコード,
				メーカープライベートコード,
				共通商品コード,
				品質非公開ﾌﾗｸﾞ,
				価格非公開ﾌﾗｸﾞ,
				指定業者CD 仕入先CD
			FROM VM_FDBﾒｰｶｰ登録商品 WHERE 指定業者CD<>0 AND ASPITﾒｰｶｰCD<>0
		) M_FDBﾒｰｶｰ登録商品ALL
	) M_FDBﾒｰｶｰ登録商品2
	ON  M_FDB企業紐付商品.業者CD = M_FDBﾒｰｶｰ登録商品2.業者CD
	AND M_FDB企業紐付商品.メーカーコード = M_FDBﾒｰｶｰ登録商品2.メーカーコード
	AND M_FDB企業紐付商品.メーカープライベートコード = M_FDBﾒｰｶｰ登録商品2.メーカープライベートコード
	AND M_FDB企業紐付商品.共通商品コード = M_FDBﾒｰｶｰ登録商品2.共通商品コード
	AND M_FDB企業紐付商品.仕入先CD = M_FDBﾒｰｶｰ登録商品2.仕入先CD
) M_全非公開ﾌﾗｸﾞ情報
GROUP BY
	M_全非公開ﾌﾗｸﾞ情報.企業CD,
	M_全非公開ﾌﾗｸﾞ情報.業者CD,
	M_全非公開ﾌﾗｸﾞ情報.メーカーコード,
	M_全非公開ﾌﾗｸﾞ情報.メーカープライベートコード,
	M_全非公開ﾌﾗｸﾞ情報.共通商品コード


GO
