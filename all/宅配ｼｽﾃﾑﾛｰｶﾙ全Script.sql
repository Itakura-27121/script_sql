--*************************************************************
--****** オブジェクト : ALLScript
--****** 更新履歴     : Revision 13.3.11 Tﾎﾟｲﾝﾄ対応
--****** 更新履歴     : Revision 18.11.1 楽天連携対応
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************


--*************************************************************
--****** オブジェクト : テーブル[A_ﾄﾞﾗｲﾊﾞｰ精算F]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_ﾄﾞﾗｲﾊﾞｰ精算F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_ﾄﾞﾗｲﾊﾞｰ精算F]
		GO

		CREATE TABLE [A_ﾄﾞﾗｲﾊﾞｰ精算F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[配達担当者CD]	[Numeric]	(8,0)	NOT NULL DEFAULT 0,
			[精算時刻]	[Varchar]	(5)	NOT NULL,
			[釣銭準備金額]	[Numeric]	(8,0)	DEFAULT 0,
			[精算金額]	[Numeric]	(8,0)	DEFAULT 0,
			[過不足金額]	[Numeric]	(8,0)	DEFAULT 0,
			[確認者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[備考]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_ﾄﾞﾗｲﾊﾞｰ精算F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日],
			[売上伝票番号],
			[配達担当者CD],
			[精算時刻]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_宅配売上伝票_値割引実績MF]
--****** 更新履歴     : Revision 9.6.22 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_宅配売上伝票_値割引実績MF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_宅配売上伝票_値割引実績MF]
		GO

		CREATE TABLE [A_宅配売上伝票_値割引実績MF] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[行番号]	[Numeric]	(2,0)	NOT NULL,
			[ｻﾌﾞ行番号]	[Numeric]	(2,0)	NOT NULL,
			[押下順]	[Numeric]	(2,0)	NOT NULL,
			[ｸｰﾎﾟﾝ番号]	[Numeric]	(8,0)	NOT NULL,
			[ｸｰﾎﾟﾝ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ｸｰﾎﾟﾝ対象]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	DEFAULT 0,
			[値割引金額]	[Numeric]	(6,0)	DEFAULT 0,
			[値割引区分]	[Numeric]	(1,0)	DEFAULT 0,
			[値割引割合]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_宅配売上伝票_値割引実績MF] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[売上日],
			[行番号],
			[ｻﾌﾞ行番号],
			[押下順],
			[ｸｰﾎﾟﾝ番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_宅配売上伝票HF]
--****** 更新履歴     : Revision 7.11.5 新規作成
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_宅配売上伝票HF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_宅配売上伝票HF]
		GO

		CREATE TABLE [A_宅配売上伝票HF] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	DEFAULT 0,
			[地域CD]	[Numeric]	(4,0)	DEFAULT 0,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[通番]	[Numeric]	(5,0)	DEFAULT 0,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[予約区分]	[Numeric]	(1,0)	DEFAULT 0,
			[予約時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[告知時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[受付日時]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[出店予定時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[配達予測時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[売上時]	[Numeric]	(2,0)	DEFAULT 0,
			[売上分]	[Numeric]	(2,0)	DEFAULT 0,
			[担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[販売区分]	[Numeric]	(1,0)	DEFAULT 0,
			[合計金額]	[Numeric]	(8,0)	DEFAULT 0,
			[値引合計]	[Numeric]	(6,0)	DEFAULT 0,
			[割引合計]	[Numeric]	(6,0)	DEFAULT 0,
			[内税消費税]	[Numeric]	(5,0)	DEFAULT 0,
			[消費税]	[Numeric]	(5,0)	DEFAULT 0,
			[支払区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ｽﾃｰﾀｽ]	[Numeric]	(1,0)	DEFAULT 0,
			[取消ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[備考1]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[備考2]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[備考3]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[修正回数]	[Numeric]	(2,0)	DEFAULT 0,
			[伝票発行ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[標準内税消費税] [numeric](5, 0)	DEFAULT 0,
			[標準消費税] [numeric](5, 0)	DEFAULT 0,
			[軽減内税消費税] [numeric](5, 0)	DEFAULT 0,
			[軽減消費税] [numeric](5, 0)	DEFAULT 0,
			CONSTRAINT [PK_A_宅配売上伝票HF] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[売上日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_宅配売上伝票MF]
--****** 更新履歴     : Revision 7.11.5 新規作成
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_宅配売上伝票MF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_宅配売上伝票MF]
		GO

		CREATE TABLE [A_宅配売上伝票MF] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[行番号]	[Numeric]	(2,0)	NOT NULL,
			[ｻﾌﾞ行番号]	[Numeric]	(2,0)	NOT NULL,
			[ｾｯﾄ区分]	[Varchar]	(3)	COLLATE Japanese_CI_AS NULL,
			[明細区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾒﾆｭｰ部門名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[商品CD]	[Numeric]	(8,0)	DEFAULT 0,
			[商品名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[設定CD1]	[Numeric]	(1,0)	DEFAULT 0,
			[設定名称1]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[設定CD2]	[Numeric]	(1,0)	DEFAULT 0,
			[設定名称2]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[設定CD3]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾄｯﾋﾟﾝｸﾞﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 9,
			[売価]	[Numeric]	(6,0)	DEFAULT 0,
			[値引後売価]	[Numeric]	(6,0)	DEFAULT 0,
			[値割引CD]	[Numeric]	(2,0)	DEFAULT 0,
			[値割引割合]	[Numeric]	(8,0)	DEFAULT 0,
			[数量]	[Money]		DEFAULT 0,
			[売価金額]	[Numeric]	(10,0)	DEFAULT 0,
			[消費税区分]	[Numeric]	(1,0)	DEFAULT 0,
			[内税消費税]	[Numeric]	(5,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[消費税率区分] [numeric](1, 0) DEFAULT 0,
			CONSTRAINT [PK_A_宅配売上伝票MF] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[売上日],
			[行番号],
			[ｻﾌﾞ行番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO




--*************************************************************
--****** オブジェクト : テーブル[A_地域別配達状況F]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_地域別配達状況F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_地域別配達状況F]
		GO

		CREATE TABLE [A_地域別配達状況F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[曜日区分]	[Numeric]	(1,0)	NOT NULL,
			[休日区分]	[Numeric]	(1,0)	NOT NULL,
			[地域CD]	[Numeric]	(8,0)	NOT NULL DEFAULT 0,
			[時間]	[Numeric]	(2,0)	NOT NULL DEFAULT 0,
			[分]	[Numeric]	(2,0)	NOT NULL DEFAULT 0,
			[平均待時間]	[Numeric]	(3,0)	DEFAULT 0,
			[平均配達時間]	[Numeric]	(3,0)	DEFAULT 0,
			[対象件数]	[Numeric]	(6,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_地域別配達状況F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[曜日区分],
			[休日区分],
			[地域CD],
			[時間],
			[分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_配達実績F]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_配達実績F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_配達実績F]
		GO

		CREATE TABLE [A_配達実績F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[配達担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[受付日時]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[出店時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[配達予測時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[帰店時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[出店待時間]	[Numeric]	(3,0)	DEFAULT 0,
			[配達所要時間]	[Numeric]	(3,0)	DEFAULT 0,
			[ｽﾃｰﾀｽ]	[Numeric]	(1,0)	DEFAULT 0,
			[精算時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[同時配達区分]	[Numeric]	(1,0)	DEFAULT 0,
			[同時配達伝票]	[Numeric]	(9,0)	DEFAULT 0,
			[遅配区分]	[Numeric]	(1,0)	DEFAULT 0,
			[自動帰店区分]	[Numeric]	(1,0)	DEFAULT 0,
			[備考]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_配達実績F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日],
			[売上伝票番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_日次締F]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_日次締F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_日次締F]
		GO

		CREATE TABLE [A_日次締F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[締担当者]	[Numeric]	(8,0)	DEFAULT 0,
			[銀行入金担当者]	[Numeric]	(8,0)	DEFAULT 0,
			[締処理終了時刻]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[ｺﾒﾝﾄ]	[Varchar]	(300)	COLLATE Japanese_CI_AS NULL,
			[ｲﾍﾞﾝﾄ]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_日次締F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_日別ﾒﾆｭｰF]
--****** 更新履歴     : Revision 7.11.27 『数量』の型をNumeric → Money
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_日別ﾒﾆｭｰF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_日別ﾒﾆｭｰF]
		GO

		CREATE TABLE [A_日別ﾒﾆｭｰF] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰCD]	[Numeric]	(8,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]	[Varchar]	(50)	NOT NULL,
			[ﾒﾆｭｰ部門名称]	[Varchar]	(50)	NOT NULL,
			[ﾒﾆｭｰ名称]	[Varchar]	(50)	NOT NULL,
			[数量]	[Money]		DEFAULT 0,
			[売価]	[Numeric]	(6,0)	NOT NULL,
			[原価]	[Numeric]	(6,0)	NOT NULL,
			[売価金額]	[Numeric]	(9,0)	DEFAULT 0,
			[原価金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_日別ﾒﾆｭｰF] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD],
			[ﾒﾆｭｰ部門CD],
			[ﾒﾆｭｰCD],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称],
			[ﾒﾆｭｰ部門名称],
			[ﾒﾆｭｰ名称],
			[売価],
			[原価]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO

--*************************************************************
--****** オブジェクト : テーブル[A_日別時間売上F]
--****** 更新履歴     : Revision 1.8.17 項目『分』の追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_日別時間売上F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_日別時間売上F]
		GO

		CREATE TABLE [A_日別時間売上F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[時間]	[Numeric]	(2,0)	NOT NULL,
			[分]	[Numeric]	(2,0)	NOT NULL,
			[O組数]	[Numeric]	(6,0)	DEFAULT 0,
			[O客数]	[Numeric]	(6,0)	DEFAULT 0,
			[O金額]	[Numeric]	(9,0)	DEFAULT 0,
			[S組数]	[Numeric]	(6,0)	DEFAULT 0,
			[S客数]	[Numeric]	(6,0)	DEFAULT 0,
			[S金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_日別時間売上F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日],
			[時間],
			[分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_日別時間別ﾒﾆｭｰF]
--****** 更新履歴     : Revision 7.11.27 『*数量』の型をNumeric → Money
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_日別時間別ﾒﾆｭｰF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_日別時間別ﾒﾆｭｰF]
		GO

		CREATE TABLE [A_日別時間別ﾒﾆｭｰF] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[売上時]	[Numeric]	(2,0)	NOT NULL,
			[売上分]	[Numeric]	(2,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰCD]	[Numeric]	(8,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]	[Varchar]	(50)	NOT NULL,
			[ﾒﾆｭｰ部門名称]	[Varchar]	(50)	NOT NULL,
			[ﾒﾆｭｰ名称]	[Varchar]	(50)	NOT NULL,
			[売価]	[Numeric]	(6,0)	NOT NULL,
			[原価]	[Numeric]	(6,0)	NOT NULL,
			[O数量]	[Money]		DEFAULT 0,
			[O売価金額]	[Numeric]	(9,0)	DEFAULT 0,
			[O原価金額]	[Numeric]	(9,0)	DEFAULT 0,
			[S数量]	[Money]		DEFAULT 0,
			[S売価金額]	[Numeric]	(9,0)	DEFAULT 0,
			[S原価金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_日別時間別ﾒﾆｭｰF] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日],
			[売上時],
			[売上分],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD],
			[ﾒﾆｭｰ部門CD],
			[ﾒﾆｭｰCD],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称],
			[ﾒﾆｭｰ部門名称],
			[ﾒﾆｭｰ名称],
			[売価],
			[原価]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_日別売上F]
--****** 更新履歴     : Revision 4.6.23 金種の桁変更 3桁→4桁
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[A_日別売上F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_日別売上F]
		GO

		CREATE TABLE [A_日別売上F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[売上年度]	[Numeric]	(4,0)	DEFAULT 0,
			[週CD]	[Numeric]	(6,0)	DEFAULT 0,
			[曜日区分]	[Numeric]	(1,0)	DEFAULT 0,
			[休日区分]	[Numeric]	(1,0)	DEFAULT 0,
			[天候]	[Numeric]	(1,0)	DEFAULT 0,
			[総売上]	[Numeric]	(9,0)	DEFAULT 0,
			[割引件数]	[Numeric]	(6,0)	DEFAULT 0,
			[割引金額]	[Numeric]	(9,0)	DEFAULT 0,
			[値引件数]	[Numeric]	(6,0)	DEFAULT 0,
			[値引金額]	[Numeric]	(9,0)	DEFAULT 0,
			[販促券件数]	[Numeric]	(6,0)	DEFAULT 0,
			[販促券金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ｻｰﾋﾞｽ料]	[Numeric]	(9,0)	DEFAULT 0,
			[純売上]	[Numeric]	(9,0)	DEFAULT 0,
			[外税対象売上]	[Numeric]	(9,0)	DEFAULT 0,
			[内税対象売上]	[Numeric]	(9,0)	DEFAULT 0,
			[非課税対象売上]	[Numeric]	(9,0)	DEFAULT 0,
			[消費税]	[Numeric]	(9,0)	DEFAULT 0,
			[内税消費税]	[Numeric]	(9,0)	DEFAULT 0,
			[組数]	[Numeric]	(6,0)	DEFAULT 0,
			[客数]	[Numeric]	(6,0)	DEFAULT 0,
			[現金売上件数]	[Numeric]	(6,0)	DEFAULT 0,
			[現金売上金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ｸﾚｼﾞｯﾄ売上件数]	[Numeric]	(6,0)	DEFAULT 0,
			[ｸﾚｼﾞｯﾄ売上金額]	[Numeric]	(9,0)	DEFAULT 0,
			[金券売上件数]	[Numeric]	(6,0)	DEFAULT 0,
			[金券売上金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ売上釣銭あり件数]	[Numeric]	(6,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ売上釣銭あり金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ売上釣銭なし件数]	[Numeric]	(6,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ売上釣銭なし金額]	[Numeric]	(9,0)	DEFAULT 0,
			[掛売売上件数]	[Numeric]	(6,0)	DEFAULT 0,
			[掛売売上金額]	[Numeric]	(9,0)	DEFAULT 0,
			[端数値引件数]	[Numeric]	(6,0)	DEFAULT 0,
			[端数値引金額]	[Numeric]	(9,0)	DEFAULT 0,
			[戻し件数]	[Numeric]	(6,0)	DEFAULT 0,
			[戻し金額]	[Numeric]	(9,0)	DEFAULT 0,
			[訂正件数]	[Numeric]	(6,0)	DEFAULT 0,
			[訂正金額]	[Numeric]	(9,0)	DEFAULT 0,
			[準備金]	[Numeric]	(9,0)	DEFAULT 0,
			[入金件数]	[Numeric]	(6,0)	DEFAULT 0,
			[入金金額]	[Numeric]	(9,0)	DEFAULT 0,
			[出金件数]	[Numeric]	(6,0)	DEFAULT 0,
			[出金金額]	[Numeric]	(9,0)	DEFAULT 0,
			[返金件数]	[Numeric]	(6,0)	DEFAULT 0,
			[返金金額]	[Numeric]	(9,0)	DEFAULT 0,
			[ﾚｼﾞ残高]	[Numeric]	(9,0)	DEFAULT 0,
			[銀行入金額]	[Numeric]	(9,0)	DEFAULT 0,
			[釣銭回収額]	[Numeric]	(9,0)	DEFAULT 0,
			[過不足]	[Numeric]	(9,0)	DEFAULT 0,
			[仕入準備金]	[Numeric]	(9,0)	DEFAULT 0,
			[仕入金]	[Numeric]	(9,0)	DEFAULT 0,
			[繰越準備金]	[Numeric]	(9,0)	DEFAULT 0,
			[入金後過不足]	[Numeric]	(9,0)	DEFAULT 0,
			[金種10000]	[Numeric]	(4,0)	DEFAULT 0,
			[金種5000]	[Numeric]	(4,0)	DEFAULT 0,
			[金種2000]	[Numeric]	(4,0)	DEFAULT 0,
			[金種1000]	[Numeric]	(4,0)	DEFAULT 0,
			[金種500]	[Numeric]	(4,0)	DEFAULT 0,
			[金種100]	[Numeric]	(4,0)	DEFAULT 0,
			[金種50]	[Numeric]	(4,0)	DEFAULT 0,
			[金種10]	[Numeric]	(4,0)	DEFAULT 0,
			[金種5]	[Numeric]	(4,0)	DEFAULT 0,
			[金種1]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[外税対象売上_標準税率分] [numeric](9,0) DEFAULT 0,
			[外税対象売上_軽減税率分] [numeric](9,0) DEFAULT 0,
			[内税対象売上_標準税率分] [numeric](9,0) DEFAULT 0,
			[内税対象売上_軽減税率分] [numeric](9,0) DEFAULT 0,
			[消費税_標準税率分] [numeric](9,0) DEFAULT 0,
			[消費税_軽減税率分] [numeric](9,0) DEFAULT 0,
			[内税消費税_標準税率分] [numeric](9,0) DEFAULT 0,
			[内税消費税_軽減税率分] [numeric](9,0) DEFAULT 0,
			CONSTRAINT [PK_A_日別売上F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_日別配達状況F]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_日別配達状況F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_日別配達状況F]
		GO

		CREATE TABLE [A_日別配達状況F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[曜日区分]	[Numeric]	(1,0)	DEFAULT 0,
			[休日区分]	[Numeric]	(1,0)	DEFAULT 0,
			[地域CD]	[Numeric]	(4,0)	NOT NULL,
			[時間]	[Numeric]	(2,0)	NOT NULL,
			[分]	[Numeric]	(2,0)	NOT NULL,
			[総件数]	[Numeric]	(4,0)	DEFAULT 0,
			[総出店待時間]	[Numeric]	(5,0)	DEFAULT 0,
			[総配達時間]	[Numeric]	(5,0)	DEFAULT 0,
			[平均待時間]	[Numeric]	(3,0)	DEFAULT 0,
			[平均配達時間]	[Numeric]	(3,0)	DEFAULT 0,
			[配達状況_30未満]	[Numeric]	(4,0)	DEFAULT 0,
			[配達状況_31以上]	[Numeric]	(4,0)	DEFAULT 0,
			[配達状況_41以上]	[Numeric]	(4,0)	DEFAULT 0,
			[配達状況_51以上]	[Numeric]	(4,0)	DEFAULT 0,
			[配達状況_61以上]	[Numeric]	(4,0)	DEFAULT 0,
			[遅配件数]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_日別配達状況F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上日],
			[地域CD],
			[時間],
			[分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_履歴_宅配売上伝票_値割引実績MF]
--****** 更新履歴     : Revision 9.6.22 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_履歴_宅配売上伝票_値割引実績MF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_履歴_宅配売上伝票_値割引実績MF]
		GO

		CREATE TABLE [A_履歴_宅配売上伝票_値割引実績MF] (
			[修正日時]	[Varchar]	(19)	NOT NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[行番号]	[Numeric]	(2,0)	NOT NULL,
			[ｻﾌﾞ行番号]	[Numeric]	(2,0)	NOT NULL,
			[押下順]	[Numeric]	(2,0)	NOT NULL,
			[ｸｰﾎﾟﾝ番号]	[Numeric]	(8,0)	NOT NULL,
			[ｸｰﾎﾟﾝ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ｸｰﾎﾟﾝ対象]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	DEFAULT 0,
			[値割引金額]	[Numeric]	(6,0)	DEFAULT 0,
			[値割引区分]	[Numeric]	(1,0)	DEFAULT 0,
			[値割引割合]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_履歴_宅配売上伝票_値割引実績MF] PRIMARY KEY CLUSTERED
			(
			[修正日時],
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[売上日],
			[行番号],
			[ｻﾌﾞ行番号],
			[押下順],
			[ｸｰﾎﾟﾝ番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_履歴_宅配売上伝票HF]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_履歴_宅配売上伝票HF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_履歴_宅配売上伝票HF]
		GO

		CREATE TABLE [A_履歴_宅配売上伝票HF] (
			[修正日時]	[Varchar]	(19)	NOT NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	DEFAULT 0,
			[地域CD]	[Numeric]	(4,0)	DEFAULT 0,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[通番]	[Numeric]	(5,0)	DEFAULT 0,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[予約区分]	[Numeric]	(1,0)	DEFAULT 0,
			[予約時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[告知時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[受付日時]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[出店予定時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[配達予測時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[売上時]	[Numeric]	(2,0)	DEFAULT 0,
			[売上分]	[Numeric]	(2,0)	DEFAULT 0,
			[担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[販売区分]	[Numeric]	(1,0)	DEFAULT 0,
			[合計金額]	[Numeric]	(8,0)	DEFAULT 0,
			[値引合計]	[Numeric]	(6,0)	DEFAULT 0,
			[割引合計]	[Numeric]	(6,0)	DEFAULT 0,
			[内税消費税]	[Numeric]	(5,0)	DEFAULT 0,
			[消費税]	[Numeric]	(5,0)	DEFAULT 0,
			[支払区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ｽﾃｰﾀｽ]	[Numeric]	(1,0)	DEFAULT 0,
			[取消ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[備考1]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[備考2]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[備考3]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[修正回数]	[Numeric]	(2,0)	DEFAULT 0,
			[伝票発行ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[標準内税消費税] [numeric](5, 0)	DEFAULT 0,
			[標準消費税] [numeric](5, 0)	DEFAULT 0,
			[軽減内税消費税] [numeric](5, 0)	DEFAULT 0,
			[軽減消費税] [numeric](5, 0)	DEFAULT 0,
			CONSTRAINT [PK_A_履歴_宅配売上伝票HF] PRIMARY KEY CLUSTERED
			(
			[修正日時],
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[売上日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[A_履歴_宅配売上伝票MF]
--****** 更新履歴     : Revision 7.11.5 新規作成

--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_履歴_宅配売上伝票MF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_履歴_宅配売上伝票MF]
		GO

		CREATE TABLE [A_履歴_宅配売上伝票MF] (
			[修正日時]	[Varchar]	(19)	NOT NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[行番号]	[Numeric]	(2,0)	NOT NULL,
			[ｻﾌﾞ行番号]	[Numeric]	(2,0)	NOT NULL,
			[ｾｯﾄ区分]	[Varchar]	(3)	COLLATE Japanese_CI_AS NULL,
			[明細区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾒﾆｭｰ部門名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[商品CD]	[Numeric]	(8,0)	DEFAULT 0,
			[商品名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[設定CD1]	[Numeric]	(1,0)	DEFAULT 0,
			[設定名称1]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[設定CD2]	[Numeric]	(1,0)	DEFAULT 0,
			[設定名称2]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[設定CD3]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾄｯﾋﾟﾝｸﾞﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 9,
			[売価]	[Numeric]	(6,0)	DEFAULT 0,
			[値引後売価]	[Numeric]	(6,0)	DEFAULT 0,
			[値割引CD]	[Numeric]	(2,0)	DEFAULT 0,
			[値割引割合]	[Numeric]	(8,0)	DEFAULT 0,
			[数量]	[Money]		DEFAULT 0,
			[売価金額]	[Numeric]	(10,0)	DEFAULT 0,
			[消費税区分]	[Numeric]	(1,0)	DEFAULT 0,
			[内税消費税]	[Numeric]	(5,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[消費税率区分] [numeric](1, 0) DEFAULT 0,
			CONSTRAINT [PK_A_履歴_宅配売上伝票MF] PRIMARY KEY CLUSTERED
			(
			[修正日時],
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[売上日],
			[行番号],
			[ｻﾌﾞ行番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[A_履歴_配達実績F]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[A_履歴_配達実績F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [A_履歴_配達実績F]
		GO

		CREATE TABLE [A_履歴_配達実績F] (
			[削除日時]	[Varchar]	(19)	NOT NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上日]	[Varchar]	(10)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[配達担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[受付日時]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[出店時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[配達予測時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[帰店時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[出店待時間]	[Numeric]	(3,0)	DEFAULT 0,
			[配達所要時間]	[Numeric]	(3,0)	DEFAULT 0,
			[ｽﾃｰﾀｽ]	[Numeric]	(1,0)	DEFAULT 0,
			[精算時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[同時配達区分]	[Numeric]	(1,0)	DEFAULT 0,
			[同時配達伝票]	[Numeric]	(9,0)	DEFAULT 0,
			[遅配区分]	[Numeric]	(1,0)	DEFAULT 0,
			[自動帰店区分]	[Numeric]	(1,0)	DEFAULT 0,
			[備考]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_A_履歴_配達実績F] PRIMARY KEY CLUSTERED
			(
			[削除日時],
			[企業CD],
			[店舗CD],
			[売上日],
			[売上伝票番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[B_勤怠F]
--****** 更新履歴     : Revision 5.3.25 項目追加(単価1～4残業時間,深夜時間)
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[B_勤怠F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [B_勤怠F]
		GO

		CREATE TABLE [B_勤怠F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[社員CD]	[Numeric]	(8,0)	NOT NULL,
			[年月日]	[Varchar]	(10)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	DEFAULT 0,
			[部署CD]	[Numeric]	(4,0)	DEFAULT 0,
			[勤務区分]	[Numeric]	(1,0)	DEFAULT 0,
			[打刻出勤時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻退勤時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻休憩1開始時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻休憩1終了時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻休憩2開始時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻休憩2終了時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻休憩3開始時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[打刻休憩3終了時間]	[Varchar]	(16)	COLLATE Japanese_CI_AS NULL,
			[出勤時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[退勤時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[休憩1開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[休憩1終了時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[休憩2開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[休憩2終了時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[休憩3開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[休憩3終了時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[実労働時間]	[Money]		DEFAULT 0,
			[単価1時間]	[Money]		DEFAULT 0,
			[単価2時間]	[Money]		DEFAULT 0,
			[単価3時間]	[Money]		DEFAULT 0,
			[単価4時間]	[Money]		DEFAULT 0,
			[休憩1時間]	[Money]		DEFAULT 0,
			[休憩2時間]	[Money]		DEFAULT 0,
			[休憩3時間]	[Money]		DEFAULT 0,
			[残業時間]	[Money]		DEFAULT 0,
			[単価1残業時間]	[Money]		DEFAULT 0,
			[単価2残業時間]	[Money]		DEFAULT 0,
			[単価3残業時間]	[Money]		DEFAULT 0,
			[単価4残業時間]	[Money]		DEFAULT 0,
			[普通残業時間]	[Money]		DEFAULT 0,
			[深夜時間]	[Money]		DEFAULT 0,
			[深夜残業時間]	[Money]		DEFAULT 0,
			[休出残業時間]	[Money]		DEFAULT 0,
			[早出時間]	[Money]		DEFAULT 0,
			[遅刻時間]	[Money]		DEFAULT 0,
			[早退時間]	[Money]		DEFAULT 0,
			[入力店舗CD]	[Numeric]	(4,0)	DEFAULT 0,
			[応援ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費]	[Money]		DEFAULT 0,
			[ｶｳﾝﾄ1]	[Numeric]	(2,0)	DEFAULT 0,
			[ｶｳﾝﾄ2]	[Numeric]	(2,0)	DEFAULT 0,
			[ｶｳﾝﾄ3]	[Numeric]	(2,0)	DEFAULT 0,
			[備考]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_B_勤怠F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[社員CD],
			[年月日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_B_勤怠F]
--****** 更新履歴     : Revision 5.3.25 項目追加(単価1～4残業時間,深夜時間)
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F1' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F1] 
		GO 

		CREATE INDEX [IDX_B_勤怠F1] ON [dbo].[B_勤怠F] (
				[更新日付]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F2' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F2] 
		GO 

		CREATE INDEX [IDX_B_勤怠F2] ON [dbo].[B_勤怠F] (
				[企業CD], 
				[店舗CD], 
				[年月日]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F3' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F3] 
		GO 

		CREATE INDEX [IDX_B_勤怠F3] ON [dbo].[B_勤怠F] (
				[企業CD], 
				[店舗CD], 
				[部署CD], 
				[年月日]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F4' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F4] 
		GO 

		CREATE INDEX [IDX_B_勤怠F4] ON [dbo].[B_勤怠F] (
				[企業CD], 
				[年月日], 
				[更新日付]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F5' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F5] 
		GO 

		CREATE INDEX [IDX_B_勤怠F5] ON [dbo].[B_勤怠F] (
				[企業CD], 
				[社員CD], 
				[年月日]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F6' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F6] 
		GO 

		CREATE INDEX [IDX_B_勤怠F6] ON [dbo].[B_勤怠F] (
				[企業CD], 
				[社員CD], 
				[店舗CD], 
				[年月日], 
				[勤務区分], 
				[実労働時間], 
				[単価1時間], 
				[単価2時間], 
				[単価3時間], 
				[単価4時間]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_B_勤怠F7' and id = object_id(N'[dbo].[B_勤怠F]')) 
		drop index [dbo].[B_勤怠F].[IDX_B_勤怠F7] 
		GO 

		CREATE INDEX [IDX_B_勤怠F7] ON [dbo].[B_勤怠F] (
				[企業CD], 
				[店舗CD], 
				[部署CD], 
				[年月日], 
				[勤務区分]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[G_棚卸F]
--****** 更新履歴     : Revision 1.12.11 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[G_棚卸F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [G_棚卸F]
		GO

		CREATE TABLE [G_棚卸F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[部門CD]	[Numeric]	(4,0)	NOT NULL,
			[年月日]	[Varchar]	(10)	NOT NULL,
			[企業食材CD]	[Varchar]	(13)	NOT NULL,
			[棚卸数]	[Money]		DEFAULT 0,
			[棚卸金額]	[Numeric]	(9,0)	DEFAULT 0,
			[棚卸単価]	[Money]		DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_G_棚卸F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[部門CD],
			[年月日],
			[企業食材CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_G_棚卸F]
--****** 更新履歴     : Revision 1.12.11 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_G_棚卸F1' and id = object_id(N'[dbo].[G_棚卸F]')) 
		drop index [dbo].[G_棚卸F].[IDX_G_棚卸F1] 
		GO 

		CREATE INDEX [IDX_G_棚卸F1] ON [dbo].[G_棚卸F] (
				[企業CD], 
				[店舗CD], 
				[部門CD], 
				[年月日]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[G_中間棚卸F]
--****** 更新履歴     : Revision 8.7.9 新規作成
--****** 更新履歴     : Revision 9.1.16 [単位CD]項目追加。　主ｷｰ変更。
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[G_中間棚卸F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [G_中間棚卸F]
		GO
		
		CREATE TABLE [G_中間棚卸F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[部門CD]	[Numeric]	(4,0)	NOT NULL,
			[年月日]	[Varchar]	(10)	NOT NULL,
			[企業食材CD]	[Varchar]	(13)	NOT NULL,
			[棚卸数]	[Money]		DEFAULT 0,
			[棚卸金額]	[Numeric]	(9,0)	DEFAULT 0,
			[棚卸単価]	[Money]		DEFAULT 0,
			[変換倍率]	[decimal]	(23,15)	NOT NULL DEFAULT 1,
			[単位CD]	[Numeric]	(4,0)	NOT NULL DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_G_中間棚卸F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[部門CD],
			[年月日],
			[企業食材CD],
			[変換倍率],
			[単位CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_ｸﾚｰﾑ区分履歴]
--****** 更新履歴     : Revision 7.11.27 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_ｸﾚｰﾑ区分履歴]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_ｸﾚｰﾑ区分履歴]
		GO

		CREATE TABLE [I_ｸﾚｰﾑ区分履歴] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[日付]	[Varchar]	(10)	NOT NULL,
			[ｸﾚｰﾑ区分]	[Numeric]	(2,0)	NOT NULL,
			[削除日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_ｸﾚｰﾑ区分履歴] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[顧客CD],
			[日付],
			[ｸﾚｰﾑ区分],
			[削除日付]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_ｸﾚｰﾑ対応履歴]
--****** 更新履歴     : Revision 7.11.27 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_ｸﾚｰﾑ対応履歴]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_ｸﾚｰﾑ対応履歴]
		GO

		CREATE TABLE [I_ｸﾚｰﾑ対応履歴] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[日付]	[Varchar]	(10)	NOT NULL,
			[対応ID]	[Numeric]	(9,0)	NOT NULL,
			[対応日付]	[Varchar]	(10)	NOT NULL,
			[対応担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[対応詳細]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[削除日付]	[Varchar]	(19)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_ｸﾚｰﾑ対応履歴] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[顧客CD],
			[日付],
			[対応ID],
			[対応日付],
			[削除日付]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_ｸﾚｰﾑ履歴]
--****** 更新履歴     : Revision 7.11.27 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_ｸﾚｰﾑ履歴]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_ｸﾚｰﾑ履歴]
		GO

		CREATE TABLE [I_ｸﾚｰﾑ履歴] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[日付]	[Varchar]	(10)	NOT NULL,
			[ｸﾚｰﾑ詳細]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[受付担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[対応完了ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[削除日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_ｸﾚｰﾑ履歴] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[売上伝票番号],
			[顧客CD],
			[日付],
			[削除日付]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_ﾃﾞｼﾙ分析結果]
--****** 更新履歴     : Revision 2.1.16 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_ﾃﾞｼﾙ分析結果]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_ﾃﾞｼﾙ分析結果]
		GO

		CREATE TABLE [I_ﾃﾞｼﾙ分析結果] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(9,0)	NOT NULL,
			[顧客総数]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数1]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数2]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数3]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数4]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数5]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数6]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数7]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数8]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数9]	[Numeric]	(9,0)	DEFAULT 0,
			[ランク別人数10]	[Numeric]	(9,0)	DEFAULT 0,
			[金額1]	[Numeric]	(9,0)	DEFAULT 0,
			[金額2]	[Numeric]	(9,0)	DEFAULT 0,
			[金額3]	[Numeric]	(9,0)	DEFAULT 0,
			[金額4]	[Numeric]	(9,0)	DEFAULT 0,
			[金額5]	[Numeric]	(9,0)	DEFAULT 0,
			[金額6]	[Numeric]	(9,0)	DEFAULT 0,
			[金額7]	[Numeric]	(9,0)	DEFAULT 0,
			[金額8]	[Numeric]	(9,0)	DEFAULT 0,
			[金額9]	[Numeric]	(9,0)	DEFAULT 0,
			[金額10]	[Numeric]	(9,0)	DEFAULT 0,
			[客数1]	[Numeric]	(9,0)	DEFAULT 0,
			[客数2]	[Numeric]	(9,0)	DEFAULT 0,
			[客数3]	[Numeric]	(9,0)	DEFAULT 0,
			[客数4]	[Numeric]	(9,0)	DEFAULT 0,
			[客数5]	[Numeric]	(9,0)	DEFAULT 0,
			[客数6]	[Numeric]	(9,0)	DEFAULT 0,
			[客数7]	[Numeric]	(9,0)	DEFAULT 0,
			[客数8]	[Numeric]	(9,0)	DEFAULT 0,
			[客数9]	[Numeric]	(9,0)	DEFAULT 0,
			[客数10]	[Numeric]	(9,0)	DEFAULT 0,
			[回数1]	[Numeric]	(9,0)	DEFAULT 0,
			[回数2]	[Numeric]	(9,0)	DEFAULT 0,
			[回数3]	[Numeric]	(9,0)	DEFAULT 0,
			[回数4]	[Numeric]	(9,0)	DEFAULT 0,
			[回数5]	[Numeric]	(9,0)	DEFAULT 0,
			[回数6]	[Numeric]	(9,0)	DEFAULT 0,
			[回数7]	[Numeric]	(9,0)	DEFAULT 0,
			[回数8]	[Numeric]	(9,0)	DEFAULT 0,
			[回数9]	[Numeric]	(9,0)	DEFAULT 0,
			[回数10]	[Numeric]	(9,0)	DEFAULT 0,
			[金額1計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額2計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額3計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額4計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額5計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額6計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額7計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額8計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額9計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額10計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数1計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数2計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数3計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数4計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数5計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数6計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数7計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数8計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数9計]	[Numeric]	(9,0)	DEFAULT 0,
			[客数10計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数1計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数2計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数3計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数4計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数5計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数6計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数7計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数8計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数9計]	[Numeric]	(9,0)	DEFAULT 0,
			[回数10計]	[Numeric]	(9,0)	DEFAULT 0,
			[金額総合計]	[Numeric]	(12,0)	DEFAULT 0,
			[客数総合計]	[Numeric]	(12,0)	DEFAULT 0,
			[回数総合計]	[Numeric]	(12,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_ﾃﾞｼﾙ分析結果] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_顧客]
--****** 更新履歴     : Revision 7.10.10 項目追加『登録日付』,『地域CD』,『都道府県』,『市区町村』,『町域』,『ﾏﾝｼｮﾝ名』,『号数』,『法人担当者』,『地図情報』。Key項目追加『店舗CD』。『電話番号』桁12→13,『住所』桁50→100
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客]
		GO

		CREATE TABLE [I_顧客] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[氏名]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
			[ｶﾅ氏名]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
			[性別]	[Numeric]	(1,0)	DEFAULT 0,
			[生年月日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[郵便番号]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[住所]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[地域CD]	[Numeric]	(4,0)	DEFAULT 0,
			[都道府県]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[市区町村]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[町域]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[ﾏﾝｼｮﾝ名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[号数]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[電話番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[FAX番号]	[Varchar]	(12)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[携帯電話]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[ﾒｰﾙｱﾄﾞﾚｽ]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[記念CD]	[Numeric]	(5,0)	DEFAULT 0,
			[記念日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[法人個人区分]	[Numeric]	(1,0)	DEFAULT 0,
			[会社名]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[ｶﾅ会社名]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[肩書]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[部署]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[役職]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[内線]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[顧客区分]	[Numeric]	(1,0)	DEFAULT 0,
			[世帯主区分]	[Numeric]	(1,0)	DEFAULT 0,
			[DM区分]	[Numeric]	(1,0)	DEFAULT 1,
			[担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾒﾓ]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[ﾒﾓ2]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[登録日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[法人担当者]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[地図情報]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[I_顧客ｻﾌﾞ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客ｻﾌﾞ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客ｻﾌﾞ]
		GO

		CREATE TABLE [I_顧客ｻﾌﾞ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[電話番号]	[Varchar]	(13)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客ｻﾌﾞ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD],
			[電話番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
GO


--*************************************************************
--****** オブジェクト : テーブル[I_顧客客層]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客客層]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客客層]
		GO

		CREATE TABLE [I_顧客客層] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[客層CD]	[Numeric]	(2,0)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客客層] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD],
			[客層CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_顧客実績]
--****** 更新履歴     : Revision 7.10.19 項目『個別分析設定1～10』追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客実績]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客実績]
		GO

		CREATE TABLE [I_顧客実績] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[来店店舗]	[Numeric]	(4,0)	DEFAULT 0,
			[来店日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[回数]	[Numeric]	(8,0)	DEFAULT 0,
			[金額]	[Numeric]	(8,0)	DEFAULT 0,
			[来店人数累計]	[Numeric]	(8,0)	DEFAULT 0,
			[来店最大人数]	[Numeric]	(8,0)	DEFAULT 0,
			[Rランク]	[Numeric]	(1,0)	DEFAULT 0,
			[Fランク]	[Numeric]	(1,0)	DEFAULT 0,
			[Mランク]	[Numeric]	(1,0)	DEFAULT 0,
			[RFM総合ランク]	[Numeric]	(1,0)	DEFAULT 0,
			[デシル金額ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル客数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル回数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル店舗金額ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル店舗客数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル店舗回数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル金額順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル客数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル回数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル店舗金額順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル店舗客数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル店舗回数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[個別分析設定1]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定2]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定3]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定4]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定5]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定6]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定7]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定8]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定9]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定10]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客実績] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_顧客実績月別推移]
--****** 更新履歴     : Revision 7.10.19 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客実績月別推移]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客実績月別推移]
		GO

		CREATE TABLE [I_顧客実績月別推移] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[年月日]	[Varchar]	(10)	NOT NULL,
			[最終購買日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[回数]	[Numeric]	(8,0)	DEFAULT 0,
			[金額]	[Numeric]	(8,0)	DEFAULT 0,
			[ｸﾚｰﾑ回数]	[Numeric]	(8,0)	DEFAULT 0,
			[最新ｸﾚｰﾑ日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[Rランク]	[Numeric]	(1,0)	DEFAULT 0,
			[Fランク]	[Numeric]	(1,0)	DEFAULT 0,
			[Mランク]	[Numeric]	(1,0)	DEFAULT 0,
			[RFM総合ランク]	[Numeric]	(1,0)	DEFAULT 0,
			[デシル金額ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル客数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル回数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル店舗金額ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル店舗客数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル店舗回数ランク]	[Numeric]	(2,0)	DEFAULT 0,
			[デシル金額順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル客数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル回数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル店舗金額順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル店舗客数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[デシル店舗回数順位]	[Numeric]	(9,0)	DEFAULT 0,
			[個別分析設定1]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定2]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定3]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定4]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定5]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定6]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定7]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定8]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定9]	[Numeric]	(1,0)	DEFAULT 0,
			[個別分析設定10]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客実績月別推移] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD],
			[年月日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_顧客履歴]
--****** 更新履歴     : Revision 7.10.19 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客履歴]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客履歴]
		GO

		CREATE TABLE [I_顧客履歴] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[ｸﾚｰﾑ回数]	[Numeric]	(8,0)	DEFAULT 0,
			[最新ｸﾚｰﾑ日付]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[注文回数]	[Numeric]	(8,0)	DEFAULT 0,
			[最新注文日付]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[初回注文日付]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[累計注文金額]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客履歴] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_顧客履歴_旧版]
--****** 更新履歴     : Revision 7.11.5 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_顧客履歴_旧版]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_顧客履歴_旧版]
		GO

		CREATE TABLE [I_顧客履歴_旧版] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[ｸﾚｰﾑ回数]	[Numeric]	(8,0)	DEFAULT 0,
			[最新ｸﾚｰﾑ日付]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[注文回数]	[Numeric]	(8,0)	DEFAULT 0,
			[最新注文日付]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[初回注文日付]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
			[累計注文金額]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_顧客履歴_旧版] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_削除_顧客]
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_削除_顧客]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_削除_顧客]
		GO

		CREATE TABLE [I_削除_顧客] (
			[削除日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[氏名]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
			[ｶﾅ氏名]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
			[性別]	[Numeric]	(1,0)	DEFAULT 0,
			[生年月日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[郵便番号]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[住所]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[地域CD]	[Numeric]	(4,0)	DEFAULT 0,
			[都道府県]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[市区町村]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[町域]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾏﾝｼｮﾝ名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[号数]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[電話番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[FAX番号]	[Varchar]	(12)	COLLATE Japanese_CI_AS NULL,
			[携帯電話]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[ﾒｰﾙｱﾄﾞﾚｽ]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[記念CD]	[Numeric]	(5,0)	DEFAULT 0,
			[記念日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[法人個人区分]	[Numeric]	(1,0)	DEFAULT 0,
			[会社名]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[ｶﾅ会社名]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[肩書]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[部署]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[役職]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[内線]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[顧客区分]	[Numeric]	(1,0)	DEFAULT 0,
			[世帯主区分]	[Numeric]	(1,0)	DEFAULT 0,
			[DM区分]	[Numeric]	(1,0)	DEFAULT 0,
			[担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[ﾒﾓ]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
			[ﾒﾓ2]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
			[登録日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[法人担当者]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[地図情報]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_削除_顧客] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO




--*************************************************************
--****** オブジェクト : テーブル[I_削除_顧客ｻﾌﾞ]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_削除_顧客ｻﾌﾞ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_削除_顧客ｻﾌﾞ]
		GO

		CREATE TABLE [I_削除_顧客ｻﾌﾞ] (
			[削除日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[電話番号]	[Varchar]	(13)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_削除_顧客ｻﾌﾞ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD],
			[電話番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[I_削除_顧客客層]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[I_削除_顧客客層]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [I_削除_顧客客層]
		GO

		CREATE TABLE [I_削除_顧客客層] (
			[削除日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[顧客CD]	[Numeric]	(8,0)	NOT NULL,
			[客層CD]	[Numeric]	(2,0)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_I_削除_顧客客層] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[顧客CD],
			[客層CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_I_顧客]
--****** 更新履歴     : Revision 7.10.10 項目追加『登録日付』,『地域CD』,『都道府県』,『市区町村』,『町域』,『ﾏﾝｼｮﾝ名』,『号数』,『法人担当者』,『地図情報』。Key項目追加『店舗CD』。『電話番号』桁12→13,『住所』桁50→100
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客1' and id = object_id(N'[dbo].[I_顧客]')) 
		drop index [dbo].[I_顧客].[IDX_I_顧客1] 
		GO 

		CREATE INDEX [IDX_I_顧客1] ON [dbo].[I_顧客] (
				[ｶﾅ氏名], 
				[氏名]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客2' and id = object_id(N'[dbo].[I_顧客]')) 
		drop index [dbo].[I_顧客].[IDX_I_顧客2] 
		GO 

		CREATE INDEX [IDX_I_顧客2] ON [dbo].[I_顧客] (
				[電話番号]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客3' and id = object_id(N'[dbo].[I_顧客]')) 
		drop index [dbo].[I_顧客].[IDX_I_顧客3] 
		GO 

		CREATE INDEX [IDX_I_顧客3] ON [dbo].[I_顧客] (
				[郵便番号], 
				[住所], 
				[都道府県], 
				[市区町村], 
				[町域]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客4' and id = object_id(N'[dbo].[I_顧客]')) 
		drop index [dbo].[I_顧客].[IDX_I_顧客4] 
		GO 

		CREATE INDEX [IDX_I_顧客4] ON [dbo].[I_顧客] (
				[地域CD]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客5' and id = object_id(N'[dbo].[I_顧客]')) 
		drop index [dbo].[I_顧客].[IDX_I_顧客5] 
		GO 

		CREATE INDEX [IDX_I_顧客5] ON [dbo].[I_顧客] (
				[都道府県], 
				[市区町村]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_I_顧客ｻﾌﾞ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客ｻﾌﾞ1' and id = object_id(N'[dbo].[I_顧客ｻﾌﾞ]')) 
		drop index [dbo].[I_顧客ｻﾌﾞ].[IDX_I_顧客ｻﾌﾞ1] 
		GO 

		CREATE INDEX [IDX_I_顧客ｻﾌﾞ1] ON [dbo].[I_顧客ｻﾌﾞ] (
				[電話番号]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_I_顧客客層]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_I_顧客客層1' and id = object_id(N'[dbo].[I_顧客客層]')) 
		drop index [dbo].[I_顧客客層].[IDX_I_顧客客層1] 
		GO 

		CREATE INDEX [IDX_I_顧客客層1] ON [dbo].[I_顧客客層] (
				[客層CD]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_I_削除_顧客ｻﾌﾞ]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_I_削除_顧客ｻﾌﾞ1' and id = object_id(N'[dbo].[I_削除_顧客ｻﾌﾞ]')) 
		drop index [dbo].[I_削除_顧客ｻﾌﾞ].[IDX_I_削除_顧客ｻﾌﾞ1] 
		GO 

		CREATE INDEX [IDX_I_削除_顧客ｻﾌﾞ1] ON [dbo].[I_削除_顧客ｻﾌﾞ] (
				[電話番号]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_I_削除_顧客客層]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_I_削除_顧客客層1' and id = object_id(N'[dbo].[I_削除_顧客客層]')) 
		drop index [dbo].[I_削除_顧客客層].[IDX_I_削除_顧客客層1] 
		GO 

		CREATE INDEX [IDX_I_削除_顧客客層1] ON [dbo].[I_削除_顧客客層] (
				[客層CD]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ｴﾘｱ]
--****** 更新履歴     : Revision 7.9.7 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ｴﾘｱ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ｴﾘｱ]
		GO

		CREATE TABLE [M_ｴﾘｱ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ｴﾘｱCD]	[Numeric]	(4,0)	NOT NULL,
			[ｴﾘｱ名称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_ｴﾘｱ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ｴﾘｱCD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_M_ｴﾘｱ]
--****** 更新履歴     : Revision 7.9.7 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_M_ｴﾘｱ1' and id = object_id(N'[dbo].[M_ｴﾘｱ]')) 
		drop index [dbo].[M_ｴﾘｱ].[IDX_M_ｴﾘｱ1] 
		GO 

		CREATE INDEX [IDX_M_ｴﾘｱ1] ON [dbo].[M_ｴﾘｱ] (
				[企業CD], 
				[店舗CD], 
				[ｴﾘｱCD], 
				[ｴﾘｱ名称]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ｸﾚｰﾑ区分]
--****** 更新履歴     : Revision 7.10.19 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ｸﾚｰﾑ区分]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ｸﾚｰﾑ区分]
		GO

		CREATE TABLE [M_ｸﾚｰﾑ区分] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[ｸﾚｰﾑ区分]	[Numeric]	(2,0)	NOT NULL,
			[ｸﾚｰﾑ名称]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_M_ｸﾚｰﾑ区分] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[ｸﾚｰﾑ区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ﾁﾗｼ配布方法]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ﾁﾗｼ配布方法]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ﾁﾗｼ配布方法]
		GO

		CREATE TABLE [M_ﾁﾗｼ配布方法] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[配布方法区分]	[Numeric]	(2,0)	NOT NULL,
			[配布方法]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[業者区分]	[Numeric]	(1,0)	DEFAULT 1,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_M_ﾁﾗｼ配布方法] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[配布方法区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ﾍﾙﾌﾟﾃﾞｽｸ情報]
--****** 更新履歴     : Revision 7.8.31 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ﾍﾙﾌﾟﾃﾞｽｸ情報]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ﾍﾙﾌﾟﾃﾞｽｸ情報]
		GO

		CREATE TABLE [M_ﾍﾙﾌﾟﾃﾞｽｸ情報] (
			[ID]	[Numeric]	(8,0)	NOT NULL,
			[会社名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[問合せ番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_M_ﾍﾙﾌﾟﾃﾞｽｸ情報] PRIMARY KEY CLUSTERED
			(
			[ID]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ]
--****** 更新履歴     : Revision 1.1.9 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ]
		GO

		CREATE TABLE [M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[業態CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[業態CD],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ﾒﾆｭｰ構成]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ﾒﾆｭｰ構成]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ﾒﾆｭｰ構成]
		GO

		CREATE TABLE [M_ﾒﾆｭｰ構成] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[業態CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	NOT NULL,
			[構成区分]	[Numeric]	(1,0)	NOT NULL,
			[設定CD]	[Numeric]	(1,0)	NOT NULL,
			[設定名称]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[設定名略称]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[初期値]	[Numeric]	(1,0)	DEFAULT 9,
			[ｻﾌﾞﾒﾆｭｰ区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_M_ﾒﾆｭｰ構成] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[業態CD],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD],
			[ﾒﾆｭｰ部門CD],
			[構成区分],
			[設定CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ﾒﾆｭｰ構成区分]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ﾒﾆｭｰ構成区分]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ﾒﾆｭｰ構成区分]
		GO

		CREATE TABLE [M_ﾒﾆｭｰ構成区分] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[業態CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	NOT NULL,
			[構成区分]	[Numeric]	(1,0)	NOT NULL,
			[構成名称]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ﾒﾆｭｰCD桁]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_M_ﾒﾆｭｰ構成区分] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[業態CD],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD],
			[構成区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_ﾒﾆｭｰ部門]
--****** 更新履歴     : Revision 1.1.9 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_ﾒﾆｭｰ部門]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_ﾒﾆｭｰ部門]
		GO

		CREATE TABLE [M_ﾒﾆｭｰ部門] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[業態CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰ部門名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_ﾒﾆｭｰ部門] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[業態CD],
			[ﾒﾆｭｰ部門CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_科目]
--****** 更新履歴     : Revision 2.3.11 項目『人件費区分』,『行番号』追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_科目]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_科目]
		GO

		CREATE TABLE [M_科目] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[科目CD]	[Numeric]	(4,0)	NOT NULL,
			[集計区分]	[Numeric]	(1,0)	DEFAULT 0,
			[集計科目CD]	[Numeric]	(4,0)	DEFAULT 0,
			[科目名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[経費区分]	[Numeric]	(1,0)	DEFAULT 0,
			[予算区分]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費区分]	[Numeric]	(1,0)	DEFAULT 0,
			[行番号]	[Numeric]	(2,0)	DEFAULT 0,
			[利率]	[Money]		DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_科目] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[科目CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_企業]
--****** 更新履歴     : Revision 1.8.10 年度ﾌﾗｸﾞ・月度ﾌﾗｸﾞ追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_企業]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_企業]
		GO

		CREATE TABLE [M_企業] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[企業名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[企業略称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[企業ｶﾅ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[代表者名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[所在地郵便番号]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[所在地1]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[所在地2]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[電話番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[FAX番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[資本金]	[Numeric]	(12,0)	DEFAULT 0,
			[年商]	[Numeric]	(12,0)	DEFAULT 0,
			[従業員数]	[Numeric]	(7,0)	DEFAULT 0,
			[ASP担当窓口]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ASP担当窓口連絡先]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ASP担当窓口副窓口]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ASP担当窓口副窓口連絡先]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[取引銀行CD]	[Numeric]	(4,0)	DEFAULT 0,
			[取引銀行支店CD]	[Numeric]	(4,0)	DEFAULT 0,
			[預金種別]	[Numeric]	(1,0)	DEFAULT 0,
			[口座番号]	[Varchar]	(7)	COLLATE Japanese_CI_AS NULL,
			[口座名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[決算月]	[Numeric]	(2,0)	DEFAULT 0,
			[決算日]	[Numeric]	(2,0)	DEFAULT 0,
			[発注締時間1]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[発注締時間2]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[発注締時間3]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[発注締時間4]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[締日]	[Numeric]	(2,0)	DEFAULT 0,
			[支払ｻｲﾄ]	[Numeric]	(1,0)	DEFAULT 0,
			[支払日]	[Numeric]	(2,0)	DEFAULT 0,
			[支払方法]	[Numeric]	(1,0)	DEFAULT 0,
			[合計端数桁数]	[Numeric]	(1,0)	DEFAULT 0,
			[合計端数処理区分]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税区分]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税計算区分]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税端数桁数]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税端数処理区分]	[Numeric]	(1,0)	DEFAULT 0,
			[仕入開始伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[仕入終了伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[仕入最終伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[支払開始伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[支払終了伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[支払最終伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[単価訂正区分]	[Numeric]	(1,0)	DEFAULT 0,
			[売掛開始伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[売掛終了伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[売掛最終伝票番号]	[Numeric]	(8,0)	DEFAULT 0,
			[週初日]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[週初曜日]	[Numeric]	(1,0)	DEFAULT 0,
			[年度ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[月度ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_企業] PRIMARY KEY CLUSTERED
			(
			[企業CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_企業仕入先]
--****** 更新履歴     : Revision 1.2.13 新規作成
--****** 更新履歴     : Revision 1.12.14 項目『相場品使用区分』追加
--****** 更新履歴     : Revision 2.3.20 項目『業者委任ﾌﾗｸﾞ』追加
--****** 更新履歴     : Revision 2.9.9 項目『自社仕入先CD』追加
--****** 更新履歴     : Revision 6.4.25 項目『伝票制御区分』追加
--****** 更新履歴     : Revision 10.7.15 項目『買掛締承認区分』追加
--****** 更新履歴     : Revision 11.4.4 項目『ﾏｽﾀ単価自動反映区分』追加
--****** 更新履歴     : Revision 12.1.17 項目『支払区分』追加
--*************************************************************
		if exists (select * from dbo.sysobjects where id = object_id(N'[M_企業仕入先]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_企業仕入先]
		GO

		CREATE TABLE [M_企業仕入先] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[仕入先CD]	[Numeric]	(8,0)	NOT NULL,
			[仕入先略称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[取引銀行CD]	[Numeric]	(4,0)	DEFAULT 0,
			[取引銀行支店CD]	[Numeric]	(4,0)	DEFAULT 0,
			[預金種別]	[Numeric]	(1,0)	DEFAULT 0,
			[口座番号]	[Varchar]	(7)	COLLATE Japanese_CI_AS NULL,
			[口座名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[発注締時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[締日]	[Numeric]	(2,0)	DEFAULT 0,
			[支払ｻｲﾄ]	[Numeric]	(1,0)	DEFAULT 0,
			[支払日]	[Numeric]	(2,0)	DEFAULT 0,
			[支払方法]	[Numeric]	(1,0)	DEFAULT 0,
			[合計端数桁数]	[Numeric]	(1,0)	DEFAULT 0,
			[合計端数処理区分]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税区分]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税計算区分]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税端数桁数]	[Numeric]	(1,0)	DEFAULT 0,
			[消費税端数処理区分]	[Numeric]	(1,0)	DEFAULT 0,
			[発注区分]	[Numeric]	(1,0)	DEFAULT 0,
			[支払通知書明細区分]	[Numeric]	(1,0)	DEFAULT 0,
			[相場品使用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[業者委任ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[自社仕入先CD]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[伝票制御区分]	[Numeric]	(1,0)	DEFAULT 0,
			[買掛締承認区分]	[Numeric]	(1,0)	DEFAULT 0,
			[食材自動承認区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾏｽﾀ単価自動反映区分]	[Numeric]	(1,0)	DEFAULT 0,
			[店舗仕入単価設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[支払区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_企業仕入先] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[仕入先CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[M_客層]
--****** 更新履歴     : Revision 1.8.22 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_客層]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_客層]
		GO

		CREATE TABLE [M_客層] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[客層CD]	[Numeric]	(2,0)	NOT NULL,
			[客層名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_客層] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[客層CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_勤怠基本]
--****** 更新履歴     : Revision 11.5.1 項目追加『休憩時間まるめ区分』『人件費表示時給者』『人件費表示日給者』『人件費表示月給者』『月給計上』『交通費計上』
--****** 更新履歴     : Revision 11.9.2 項目追加『人件費適用区分』『ｼﾌﾄ反映ﾌﾗｸﾞ』
--****** 更新履歴     : Revision 13.3.12 項目追加『人件費表示区分』
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_勤怠基本]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_勤怠基本]
		GO

		CREATE TABLE [M_勤怠基本] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[締日]	[Numeric]	(2,0)	DEFAULT 0,
			[月度ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[締日PA]	[Numeric]	(2,0)	DEFAULT 0,
			[月度ﾌﾗｸﾞPA]	[Numeric]	(1,0)	DEFAULT 0,
			[日付切替時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[単価1開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL DEFAULT '05:00',
			[深夜区分1]	[Numeric]	(1,0)	DEFAULT 0,
			[単価2開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL DEFAULT '22:00',
			[深夜区分2]	[Numeric]	(1,0)	DEFAULT 1,
			[単価3開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[深夜区分3]	[Numeric]	(1,0)	DEFAULT 0,
			[単価4開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[深夜区分4]	[Numeric]	(1,0)	DEFAULT 0,
			[金額計算端数]	[Numeric]	(1,0)	DEFAULT 0,
			[深夜残業率]	[Money]		DEFAULT 0,
			[休出残業率]	[Money]		DEFAULT 0,
			[出勤時間]	[Numeric]	(2,0)	DEFAULT 0,
			[出勤まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[遅刻時間]	[Numeric]	(2,0)	DEFAULT 0,
			[遅刻まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[早退時間]	[Numeric]	(2,0)	DEFAULT 0,
			[早退まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[休憩時間]	[Numeric]	(2,0)	DEFAULT 0,
			[休憩まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[普通残業上限]	[Money]		DEFAULT 0,
			[深夜残業上限]	[Money]		DEFAULT 0,
			[休出残業上限]	[Money]		DEFAULT 0,
			[普通残業端数]	[Numeric]	(2,0)	DEFAULT 0,
			[普通残業まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[深夜残業端数]	[Numeric]	(2,0)	DEFAULT 0,
			[深夜残業まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[休出残業端数]	[Numeric]	(2,0)	DEFAULT 0,
			[休出残業まるめ]	[Numeric]	(1,0)	DEFAULT 0,
			[WEB修正区分]	[Numeric]	(1,0)	DEFAULT 0,
			[EXE修正区分]	[Numeric]	(1,0)	DEFAULT 0,
			[退勤時間設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費まるめ区分]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費適用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ｼﾌﾄ反映ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[ｶｳﾝﾄ1名称]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[ｶｳﾝﾄ2名称]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[ｶｳﾝﾄ3名称]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[本部承認区分]	[Numeric]	(1,0)	DEFAULT 0,
			[新旧勤怠管理区分]	[Numeric]	(1,0)	DEFAULT 0,
			[休憩打刻区分]	[Numeric]	(1,0)	DEFAULT 0,
			[休憩設定時間1]	[Numeric]	(2,0)	DEFAULT 0,
			[休憩設定時間2]	[Numeric]	(2,0)	DEFAULT 0,
			[静紋最大登録数]	[Numeric]	(2,0)	DEFAULT 2,
			[休憩時間まるめ区分]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費表示時給者]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費表示日給者]	[Numeric]	(1,0)	DEFAULT 0,
			[人件費表示月給者]	[Numeric]	(1,0)	DEFAULT 0,
			[月給計上]	[Numeric]	(1,0)	DEFAULT 1,
			[交通費計上]	[Numeric]	(1,0)	DEFAULT 1,
			[人件費表示区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_勤怠基本] PRIMARY KEY CLUSTERED
			(
			[企業CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[M_顧客分析設定]
--****** 更新履歴     : Revision 2.3.28 項目『店CD』追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_顧客分析設定]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_顧客分析設定]
		GO

		CREATE TABLE [M_顧客分析設定] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[分析範囲]	[Numeric]	(2)	DEFAULT 0,
			[R2日付]	[Numeric]	(8,0)	DEFAULT 0,
			[R3日付]	[Numeric]	(8,0)	DEFAULT 0,
			[R4日付]	[Numeric]	(8,0)	DEFAULT 0,
			[R5日付]	[Numeric]	(8,0)	DEFAULT 0,
			[F2回数]	[Numeric]	(8,0)	DEFAULT 0,
			[F3回数]	[Numeric]	(8,0)	DEFAULT 0,
			[F4回数]	[Numeric]	(8,0)	DEFAULT 0,
			[F5回数]	[Numeric]	(8,0)	DEFAULT 0,
			[M2金額]	[Numeric]	(8,0)	DEFAULT 0,
			[M3金額]	[Numeric]	(8,0)	DEFAULT 0,
			[M4金額]	[Numeric]	(8,0)	DEFAULT 0,
			[M5金額]	[Numeric]	(8,0)	DEFAULT 0,
			[R指数]	[Numeric]	(8,0)	DEFAULT 0,
			[F指数]	[Numeric]	(8,0)	DEFAULT 0,
			[M指数]	[Numeric]	(8,0)	DEFAULT 0,
			[予約2ﾗﾝｸ率]	[Numeric]	(3,0)	DEFAULT 0,
			[予約3ﾗﾝｸ率]	[Numeric]	(3,0)	DEFAULT 0,
			[予約4ﾗﾝｸ率]	[Numeric]	(3,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_顧客分析設定] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_顧客分析個別設定]
--****** 更新履歴     : Revision 7.9.4 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_顧客分析個別設定]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_顧客分析個別設定]
		GO

		CREATE TABLE [M_顧客分析個別設定] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[設定番号]	[Numeric]	(2,0)	NOT NULL,
			[分析設定名称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[R数値]	[Numeric]	(5,0)	DEFAULT 0,
			[R区分]	[Numeric]	(1,0)	DEFAULT 0,
			[F数値]	[Numeric]	(5,0)	DEFAULT 0,
			[F区分]	[Numeric]	(1,0)	DEFAULT 0,
			[M数値]	[Numeric]	(8,0)	DEFAULT 0,
			[M区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_顧客分析個別設定] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[設定番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_在庫ｺﾝﾄﾛｰﾙ]
--****** 更新履歴     : Revision 2.1.17 新規作成
--****** 更新履歴     : Revision 2.4.8 項目『理論在庫表示区分』追加
--****** 更新履歴     : Revision 2.4.24 項目『曜日棚卸区分1～7』,『月末棚卸区分』,『棚卸日表示区分』追加
--****** 更新履歴     : Revision 5.11.15 項目『自動振替確定区分』追加
--****** 更新履歴     : Revision 9.1.15 項目『単価単位使用区分』,『発注単位使用区分』,『棚卸単位使用区分』,『調理単位使用区分』
--****** 更新履歴     : Revision 9.5.20 項目『分類別棚卸区分』追加
--****** 更新履歴     : Revision 13.4.22 項目『売上出庫ﾌﾗｸﾞ』追加
--****** 更新履歴     : Revision 13.5.24 項目『経費科目在庫計上区分』,『単価計算区分2』追加
--****** 更新履歴     : Revision 13.6.3 項目『棚卸理論値使用区分』追加
--****** 更新履歴     : Revision 13.7.2 項目『部門別売上使用区分』追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_在庫ｺﾝﾄﾛｰﾙ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_在庫ｺﾝﾄﾛｰﾙ]
		GO

		CREATE TABLE [M_在庫ｺﾝﾄﾛｰﾙ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[締年月]	[Varchar]	(7)	COLLATE Japanese_CI_AS NULL,
			[単価計算区分]	[Numeric]	(1,0)	DEFAULT 0,
			[理論在庫表示区分]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分1]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分2]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分3]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分4]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分5]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分6]	[Numeric]	(1,0)	DEFAULT 0,
			[曜日棚卸区分7]	[Numeric]	(1,0)	DEFAULT 0,
			[月末棚卸区分]	[Numeric]	(1,0)	DEFAULT 0,
			[棚卸日表示区分]	[Numeric]	(1,0)	DEFAULT 0,
			[自動振替確定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[単価単位使用区分]	[Numeric]	(1,0)	DEFAULT 2,
			[発注単位使用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[棚卸単位使用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[調理単位使用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[分類別棚卸区分]	[Numeric]	(1,0)	DEFAULT 0,
			[売上出庫ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[経費科目在庫計上区分]	[Numeric]	(1,0)	DEFAULT 1,
			[単価計算区分2]	[Numeric]	(1,0)	DEFAULT 0,
			[棚卸理論値使用区分]	[Numeric]	(1,0)	DEFAULT 1,
			[部門別売上使用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_在庫ｺﾝﾄﾛｰﾙ] PRIMARY KEY CLUSTERED
			(
			[企業CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[M_祝祭日]
--****** 更新履歴     : Revision 1.8.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_祝祭日]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_祝祭日]
		GO

		CREATE TABLE [M_祝祭日] (
			[年月日]	[Varchar]	(10)	NOT NULL,
			[名称]	[Varchar]	(12)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_祝祭日] PRIMARY KEY CLUSTERED
			(
			[年月日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_大分類]
--****** 更新履歴     : Revision 1.1.9 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_大分類]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_大分類]
		GO

		CREATE TABLE [M_大分類] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[大分類CD]	[Numeric]	(4,0)	NOT NULL,
			[大分類名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[科目CD]	[Numeric]	(4,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_大分類] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[大分類CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_単価時間設定]
--****** 更新履歴     : Revision 6.12.22 項目『特定単価UP区分』追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_単価時間設定]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_単価時間設定]
		GO

		CREATE TABLE [M_単価時間設定] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[業態CD]	[Numeric]	(4,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[適用区分]	[Numeric]	(1,0)	NOT NULL,
			[単価1開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[単価1UP設定]	[Money]		DEFAULT 0,
			[単価1UP設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[深夜区分1]	[Numeric]	(1,0)	DEFAULT 0,
			[単価2開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[単価2UP設定]	[Money]		DEFAULT 0,
			[単価2UP設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[深夜区分2]	[Numeric]	(1,0)	DEFAULT 0,
			[単価3開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[単価3UP設定]	[Money]		DEFAULT 0,
			[単価3UP設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[深夜区分3]	[Numeric]	(1,0)	DEFAULT 0,
			[単価4開始時間]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[単価4UP設定]	[Money]		DEFAULT 0,
			[単価4UP設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[深夜区分4]	[Numeric]	(1,0)	DEFAULT 0,
			[残業UP設定]	[Money]		DEFAULT 0,
			[残業UP設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[基本単価UP設定]	[Money]		DEFAULT 0,
			[基本単価UP設定区分]	[Numeric]	(1,0)	DEFAULT 0,
			[特定単価UP区分]	[Numeric]	(1,0)	DEFAULT 0,
			[特殊日付FROM]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[特殊日付TO]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_単価時間設定] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[業態CD],
			[店舗CD],
			[適用区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_店舗]
--****** 更新履歴     : Revision 6.9.7 項目『真FC区分』追加  元のFC区分は店舗単価適用区分として使用
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_店舗]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_店舗]
		GO

		CREATE TABLE [M_店舗] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[店舗名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[店舗ｶﾅ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[組織上位CD]	[Numeric]	(4,0)	DEFAULT 0,
			[組織下位CD]	[Numeric]	(4,0)	DEFAULT 0,
			[業態CD]	[Numeric]	(4,0)	DEFAULT 0,
			[地区CD]	[Numeric]	(4,0)	DEFAULT 0,
			[店長名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[所在地郵便番号]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[所在地1]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[所在地2]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[電話番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[FAX番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[ﾒｰﾙｱﾄﾞﾚｽ]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[坪数]	[Numeric]	(5,0)	DEFAULT 0,
			[席数]	[Numeric]	(5,0)	DEFAULT 0,
			[賃貸料]	[Numeric]	(8,0)	DEFAULT 0,
			[店舗区分]	[Numeric]	(1,0)	DEFAULT 0,
			[FC区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾒﾆｭｰ発注区分]	[Numeric]	(1,0)	DEFAULT 0,
			[自動発注区分]	[Numeric]	(1,0)	DEFAULT 0,
			[FCｵｰﾅｰ企業CD]	[Numeric]	(8,0)	DEFAULT 0,
			[FCｻﾞｰ企業CD]	[Numeric]	(8,0)	DEFAULT 0,
			[真FC区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_店舗] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_店舗住所]
--****** 更新履歴     : Revision 7.7.11 項目『郵便番号』,『町域名』,『ｴﾘｱCD』,『地域CD』,『ﾕｰｻﾞID』,『更新日付』追加、Key設定『企業CD』,『店舗CD』,『郵便番号』,『都道府県名』,『市区町村名』,『町域名』,『世帯数』 
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_店舗住所]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_店舗住所]
		GO

		CREATE TABLE [M_店舗住所] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(8,0)	NOT NULL,
			[ｴﾘｱCD]	[Numeric]	(4,0)	DEFAULT 0,
			[地域CD]	[Numeric]	(4,0)	NOT NULL,
			[郵便番号]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[都道府県名]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[市区町村名]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[町域名]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[地域名称]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[地域ｶﾅ名称]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[世帯数]	[Numeric]	(6,0)	DEFAULT 0,
			[配達予測時間]	[Numeric]	(3,0)	DEFAULT 0,
			[規定ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_店舗住所] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[地域CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_M_店舗住所]
--****** 更新履歴     : Revision 7.7.11 項目『郵便番号』,『町域名』,『ｴﾘｱCD』,『地域CD』,『ﾕｰｻﾞID』,『更新日付』追加、Key設定『企業CD』,『店舗CD』,『郵便番号』,『都道府県名』,『市区町村名』,『町域名』,『世帯数』 
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所1' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所1] 
		GO 

		CREATE INDEX [IDX_M_店舗住所1] ON [dbo].[M_店舗住所] (
				[企業CD], 
				[店舗CD]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所2' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所2] 
		GO 

		CREATE INDEX [IDX_M_店舗住所2] ON [dbo].[M_店舗住所] (
				[企業CD], 
				[店舗CD], 
				[ｴﾘｱCD]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所3' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所3] 
		GO 

		CREATE INDEX [IDX_M_店舗住所3] ON [dbo].[M_店舗住所] (
				[企業CD], 
				[店舗CD], 
				[ｴﾘｱCD], 
				[地域CD]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所4' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所4] 
		GO 

		CREATE INDEX [IDX_M_店舗住所4] ON [dbo].[M_店舗住所] (
				[企業CD], 
				[店舗CD], 
				[町域名]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所5' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所5] 
		GO 

		CREATE INDEX [IDX_M_店舗住所5] ON [dbo].[M_店舗住所] (
				[企業CD], 
				[店舗CD], 
				[地域名称]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所6' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所6] 
		GO 

		CREATE INDEX [IDX_M_店舗住所6] ON [dbo].[M_店舗住所] (
				[企業CD], 
				[店舗CD], 
				[地域ｶﾅ名称]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_M_店舗住所7' and id = object_id(N'[dbo].[M_店舗住所]')) 
		drop index [dbo].[M_店舗住所].[IDX_M_店舗住所7] 
		GO 

		CREATE INDEX [IDX_M_店舗住所7] ON [dbo].[M_店舗住所] (
				[郵便番号]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_販売形態]
--****** 更新履歴     : Revision 7.11.9 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_販売形態]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_販売形態]
		GO

		CREATE TABLE [M_販売形態] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[販売区分]	[Numeric]	(2,0)	NOT NULL,
			[販売形態]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_販売形態] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[販売区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_販売形態割引]
--****** 更新履歴     : Revision 7.11.14 新規作成
--****** 更新履歴     : Revision 9.6.23 項目10、11追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_販売形態割引]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_販売形態割引]
		GO

		CREATE TABLE [M_販売形態割引] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	NOT NULL,
			[ｻｲｽﾞCD]	[Numeric]	(2,0)	NOT NULL,
			[販売区分]	[Numeric]	(2,0)	NOT NULL,
			[割引区分]	[Numeric]	(1,0)	NOT NULL,
			[値割引]	[Money]		DEFAULT 0,
			[ｷｬﾝﾍﾟｰﾝ適用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾄｯﾋﾟﾝｸﾞ適用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_販売形態割引] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD],
			[ﾒﾆｭｰ部門CD],
			[ｻｲｽﾞCD],
			[販売区分],
			[割引区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[M_備考]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_備考]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_備考]
		GO

		CREATE TABLE [M_備考] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[備考]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[表示順]	[Numeric]	(2,0)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_M_備考] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[表示順]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO

--*************************************************************
--****** オブジェクト : テーブル[M_部門]
--****** 更新履歴     : Revision 1.1.9 新規作成
--****** 更新履歴     : Revision 10.9.1 『終了日付』追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_部門]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_部門]
		GO

		CREATE TABLE [M_部門] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[部門CD]	[Numeric]	(4,0)	NOT NULL,
			[部門名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[部門ｶﾅ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[終了日付]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_部門] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[部門CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[M_補助科目]
--****** 更新履歴     : Revision 1.12.5 新規登録
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[M_補助科目]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [M_補助科目]
		GO

		CREATE TABLE [M_補助科目] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[科目CD]	[Numeric]	(4,0)	NOT NULL,
			[補助科目CD]	[Numeric]	(4,0)	NOT NULL,
			[補助科目名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_M_補助科目] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[科目CD],
			[補助科目CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ｵｰﾀﾞﾌﾞｯｸ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ｵｰﾀﾞﾌﾞｯｸ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ｵｰﾀﾞﾌﾞｯｸ]
		GO

		CREATE TABLE [P_ｵｰﾀﾞﾌﾞｯｸ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[発注分類CD]	[Numeric]	(5,0)	NOT NULL,
			[食材CD]	[Varchar]	(13)	NOT NULL,
			[優先順位]	[Numeric]	(4,0)	DEFAULT 9999,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_ｵｰﾀﾞﾌﾞｯｸ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[発注分類CD],
			[食材CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ｷｬﾝﾍﾟｰﾝ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--****** 更新履歴     : Revision 9.6.23 項目4、6追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ｷｬﾝﾍﾟｰﾝ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ｷｬﾝﾍﾟｰﾝ]
		GO

		CREATE TABLE [P_ｷｬﾝﾍﾟｰﾝ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	NOT NULL DEFAULT 0,
			[分類CD]	[Numeric]	(1,0)	NOT NULL,
			[ﾒﾆｭｰCD]	[Numeric]	(8,0)	NOT NULL,
			[ｷｬﾝﾍﾟｰﾝﾒﾆｭｰ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[設定CD1]	[Numeric]	(1,0)	NOT NULL,
			[設定CD2]	[Numeric]	(1,0)	NOT NULL,
			[ｷｬﾝﾍﾟｰﾝ価格]	[Numeric]	(6,0)	DEFAULT 0,
			CONSTRAINT [PK_P_ｷｬﾝﾍﾟｰﾝ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ﾁﾗｼ識別番号],
			[分類CD],
			[ﾒﾆｭｰCD],
			[設定CD1],
			[設定CD2]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : インデックス[IDX_P_ｷｬﾝﾍﾟｰﾝ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

--*************************************************************
--****** オブジェクト : インデックス[IDX_P_ｷｬﾝﾍﾟｰﾝ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--****** 更新履歴     : Revision 9.6.23 項目4、6追加
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_P_ｷｬﾝﾍﾟｰﾝ1' and id = object_id(N'[dbo].[P_ｷｬﾝﾍﾟｰﾝ]')) 
		drop index [dbo].[P_ｷｬﾝﾍﾟｰﾝ].[IDX_P_ｷｬﾝﾍﾟｰﾝ1] 
		GO 

		CREATE INDEX [IDX_P_ｷｬﾝﾍﾟｰﾝ1] ON [dbo].[P_ｷｬﾝﾍﾟｰﾝ] (
				[ﾁﾗｼ識別番号], 
				[分類CD]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ｸｰﾎﾟﾝ]
--****** 更新履歴     : Revision 9.6.22 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ｸｰﾎﾟﾝ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ｸｰﾎﾟﾝ]
		GO

		CREATE TABLE [P_ｸｰﾎﾟﾝ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ｸｰﾎﾟﾝ番号]	[Numeric]	(8,0)	NOT NULL,
			[ｸｰﾎﾟﾝ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ｸｰﾎﾟﾝ対象]	[Numeric]	(1,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ内容]	[Money]		DEFAULT 0,
			[ﾄｯﾋﾟﾝｸﾞ適用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾁﾗｼ連携区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	DEFAULT 0,
			[ｸｰﾎﾟﾝ開始]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[ｸｰﾎﾟﾝ終了]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[優先順位]	[Numeric]	(4,0)	DEFAULT 0,
			CONSTRAINT [PK_P_ｸｰﾎﾟﾝ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ｸｰﾎﾟﾝ番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[P_ｻﾌﾞﾒﾆｭｰ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ｻﾌﾞﾒﾆｭｰ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ｻﾌﾞﾒﾆｭｰ]
		GO
		CREATE TABLE [P_ｻﾌﾞﾒﾆｭｰ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰCD]	[Numeric]	(8,0)	NOT NULL,
			[設定CD1]	[Numeric]	(1,0)	NOT NULL,
			[設定CD2]	[Numeric]	(1,0)	NOT NULL,
			[ｻﾌﾞﾒﾆｭｰ名称]	[Varchar]	(40)	NOT NULL,
			[順位]	[Numeric]	(32,0)	DEFAULT 0,
			CONSTRAINT [PK_P_ｻﾌﾞﾒﾆｭｰ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ﾒﾆｭｰCD],
			[設定CD1],
			[設定CD2],
			[ｻﾌﾞﾒﾆｭｰ名称]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ﾁﾗｼｴﾘｱ]
--****** 更新履歴     : Revision 8.2.18 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ﾁﾗｼｴﾘｱ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ﾁﾗｼｴﾘｱ]
		GO

		CREATE TABLE [P_ﾁﾗｼｴﾘｱ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL DEFAULT 0,
			[ﾁﾗｼｴﾘｱCD]	[Numeric]	(4,0)	NOT NULL,
			[ﾁﾗｼｴﾘｱ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[配布方法区分]	[Numeric]	(2,0)	NOT NULL,
			[業者区分]	[Numeric]	(1,0)	NOT NULL DEFAULT 1,
			[配布業者]	[Varchar]	(20)	NOT NULL,
			[地域CD]	[Numeric]	(4,0)	NOT NULL DEFAULT 0,
			[構成比]	[Money]		DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_ﾁﾗｼｴﾘｱ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ﾁﾗｼｴﾘｱCD],
			[配布方法区分],
			[業者区分],
			[配布業者],
			[地域CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ﾄﾗﾌﾞﾙｼｭｰﾃｨﾝｸﾞ]
--****** 更新履歴     : Revision 7.11.26 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ﾄﾗﾌﾞﾙｼｭｰﾃｨﾝｸﾞ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ﾄﾗﾌﾞﾙｼｭｰﾃｨﾝｸﾞ]
		GO

		CREATE TABLE [P_ﾄﾗﾌﾞﾙｼｭｰﾃｨﾝｸﾞ] (
			[確認No]	[Numeric]	(2,0)	NOT NULL,
			[確認内容]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_P_ﾄﾗﾌﾞﾙｼｭｰﾃｨﾝｸﾞ] PRIMARY KEY CLUSTERED
			(
			[確認No]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[P_ﾏｽﾀ取込結果]
--****** 更新履歴     : Revision 7.9.26 新規作成
--****** 更新履歴     : Revision 8.4.11 項目「起動ﾌﾗｸﾞ」追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ﾏｽﾀ取込結果]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ﾏｽﾀ取込結果]
		GO



		CREATE TABLE [P_ﾏｽﾀ取込結果] (
			[営業日]	[Varchar]	(19)	NOT NULL,
			[取込開始]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[取込完了]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[経過時間]	[Numeric]	(5,0)	DEFAULT 0,
			[送信時刻]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[起動ﾌﾗｸﾞ]	[Numeric]	(1,0)	DEFAULT 0,
			CONSTRAINT [PK_P_ﾏｽﾀ取込結果] PRIMARY KEY CLUSTERED
			(
			[営業日]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ﾒﾆｭｰ価格]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ﾒﾆｭｰ価格]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ﾒﾆｭｰ価格]
		GO

		CREATE TABLE [P_ﾒﾆｭｰ価格] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰCD]	[Numeric]	(8,0)	NOT NULL,
			[設定CD1]	[Numeric]	(1,0)	NOT NULL,
			[設定CD2]	[Numeric]	(1,0)	NOT NULL,
			[売価]	[Numeric]	(8,0)	DEFAULT 0,
			[原価]	[Numeric]	(8,0)	DEFAULT 0,
			[原価率]	[Money]		DEFAULT 0,
			[消費税区分]	[Numeric]	(1,0)	DEFAULT 0,
			[新売価]	[Numeric]	(8,0)	DEFAULT 0,
			[新原価]	[Numeric]	(8,0)	DEFAULT 0,
			[新原価率]	[Money]		DEFAULT 0,
			[新消費税区分]	[Numeric]	(1,0)	DEFAULT 0,
			CONSTRAINT [PK_P_ﾒﾆｭｰ価格] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ﾒﾆｭｰCD],
			[設定CD1],
			[設定CD2]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_ﾒﾆｭｰ詳細]
--****** 更新履歴     : Revision 7.10.2 新規作成
--****** 更新履歴     : Revision 9.6.23 項目12追加
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_ﾒﾆｭｰ詳細]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_ﾒﾆｭｰ詳細]
		GO

		CREATE TABLE [P_ﾒﾆｭｰ詳細] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[ﾒﾆｭｰCD]	[Numeric]	(8,0)	NOT NULL,
			[ﾒﾆｭｰ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ｶﾅ名称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[終了日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[ﾒﾆｭｰ部門CD]	[Numeric]	(4,0)	DEFAULT 0,
			[商品情報]	[Varchar]	(200)	COLLATE Japanese_CI_AS NULL,
			[Button_Color]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
			[予約日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[通常ﾒﾆｭｰ表示区分]	[Numeric]	(1,0)	DEFAULT 0,
			[新消費税率区分開始日] [varchar](10) DEFAULT '9999/99/99',
			[消費税率区分] [numeric](1, 0) DEFAULT 1,
			[新消費税率区分] [numeric](1, 0) DEFAULT 1,
			CONSTRAINT [PK_P_ﾒﾆｭｰ詳細] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[ﾒﾆｭｰCD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[P_権限]
--****** 更新履歴     : Revision 7.11.13 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_権限]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_権限]
		GO

		CREATE TABLE [P_権限] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[権限区分]	[Numeric]	(1,0)	NOT NULL,
			[ﾊﾟｽﾜｰﾄﾞ]	[Varchar]	(16)	COLLATE Japanese_CS_AS NULL,
			[更新日付]	[varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			CONSTRAINT [PK_P_権限] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[権限区分]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_支払先]
--****** 更新履歴     : Revision 7.10.20 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_支払先]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_支払先]
		GO

		CREATE TABLE [P_支払先] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[支払先]	[Varchar]	(50)	NOT NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_支払先] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[支払先]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_P_支払先]
--****** 更新履歴     : Revision 7.10.20 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_P_支払先1' and id = object_id(N'[dbo].[P_支払先]')) 
		drop index [dbo].[P_支払先].[IDX_P_支払先1] 
		GO 

		CREATE INDEX [IDX_P_支払先1] ON [dbo].[P_支払先] (
				[企業CD], 
				[店舗CD]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_P_支払先2' and id = object_id(N'[dbo].[P_支払先]')) 
		drop index [dbo].[P_支払先].[IDX_P_支払先2] 
		GO 

		CREATE INDEX [IDX_P_支払先2] ON [dbo].[P_支払先] (
				[企業CD], 
				[店舗CD]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_時間帯]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_時間帯]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_時間帯]
		GO

		CREATE TABLE [P_時間帯] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[出力順]	[Numeric]	(2,0)	NOT NULL,
			[開始時間]	[Numeric]	(2,0)	DEFAULT 0,
			[終了時間]	[Numeric]	(2,0)	DEFAULT 0,
			[開始分]	[Numeric]	(2,0)	DEFAULT 0,
			[終了分]	[Numeric]	(2,0)	DEFAULT 0,
			[時間帯名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_時間帯] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[出力順]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_社員]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_社員]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_社員]
		GO

		CREATE TABLE [P_社員] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	DEFAULT 0,
			[部署CD]	[Numeric]	(4,0)	DEFAULT 0,
			[社員CD]	[Numeric]	(8,0)	NOT NULL,
			[社員区分]	[Numeric]	(1,0)	DEFAULT 0,
			[氏名]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ｶﾅ氏名]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[応援区分]	[Numeric]	(1,0)	DEFAULT 0,
			[出退勤管理区分]	[Numeric]	(1,0)	DEFAULT 0,
			[給与区分]	[Numeric]	(1,0)	DEFAULT 0,
			[新単価開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[日給]	[Numeric]	(5,0)	DEFAULT 0,
			[基本単価]	[Numeric]	(5,0)	DEFAULT 0,
			[単価1]	[Numeric]	(5,0)	DEFAULT 0,
			[単価2]	[Numeric]	(5,0)	DEFAULT 0,
			[単価3]	[Numeric]	(5,0)	DEFAULT 0,
			[単価4]	[Numeric]	(5,0)	DEFAULT 0,
			[単価UP適用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[新日給]	[Numeric]	(5,0)	DEFAULT 0,
			[新基本単価]	[Numeric]	(5,0)	DEFAULT 0,
			[新単価1]	[Numeric]	(5,0)	DEFAULT 0,
			[新単価2]	[Numeric]	(5,0)	DEFAULT 0,
			[新単価3]	[Numeric]	(5,0)	DEFAULT 0,
			[新単価4]	[Numeric]	(5,0)	DEFAULT 0,
			[新単価UP適用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[新店舗開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[新店舗CD]	[Numeric]	(4,0)	DEFAULT 0,
			[新部署CD]	[Numeric]	(4,0)	DEFAULT 0,
			[基本開始時間0]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間0]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間0]	[Money]		DEFAULT 0,
			[基本開始時間1]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間1]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間1]	[Money]		DEFAULT 0,
			[基本開始時間2]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間2]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間2]	[Money]		DEFAULT 0,
			[基本開始時間3]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間3]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間3]	[Money]		DEFAULT 0,
			[基本開始時間4]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間4]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間4]	[Money]		DEFAULT 0,
			[基本開始時間5]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間5]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間5]	[Money]		DEFAULT 0,
			[基本開始時間6]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間6]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間6]	[Money]		DEFAULT 0,
			[基本開始時間7]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本終了時間7]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[基本勤務時間7]	[Money]		DEFAULT 0,
			CONSTRAINT [PK_P_社員] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[社員CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_出金明細F]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************


		if exists (select * from dbo.sysobjects where id = object_id(N'[P_出金明細F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_出金明細F]
		GO

		CREATE TABLE [P_出金明細F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[年月日]	[Varchar]	(10)	NOT NULL,
			[経費区分]	[Numeric]	(1,0)	NOT NULL,
			[科目CD]	[Numeric]	(4,0)	NOT NULL,
			[補助科目CD]	[Numeric]	(4,0)	NOT NULL,
			[食材CD]	[Varchar]	(13)	NOT NULL,
			[明細ID]	[Numeric]	(8,0)	NOT NULL,
			[単価]	[Money]	DEFAULT 0,
			[金額]	[Numeric]	(9,0)	DEFAULT 0,
			[消費税]	[Numeric]	(9,0)	DEFAULT 0,
			[数量]	[Money]		DEFAULT 0,
			[担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
			[支払先]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[備考]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[消費税率区分] [numeric](1, 0) DEFAULT 1,
			CONSTRAINT [PK_P_出金明細F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[年月日],
			[経費区分],
			[科目CD],
			[補助科目CD],
			[食材CD],
			[明細ID]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO

--*************************************************************
--****** オブジェクト : インデックス[IDX_P_出金明細F]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_P_出金明細F1' and id = object_id(N'[dbo].[P_出金明細F]')) 
		drop index [dbo].[P_出金明細F].[IDX_P_出金明細F1] 
		GO 

		CREATE INDEX [IDX_P_出金明細F1] ON [dbo].[P_出金明細F] (
				[企業CD], 
				[店舗CD], 
				[年月日], 
				[経費区分], 
				[科目CD], 
				[補助科目CD]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_P_出金明細F2' and id = object_id(N'[dbo].[P_出金明細F]')) 
		drop index [dbo].[P_出金明細F].[IDX_P_出金明細F2] 
		GO 

		CREATE INDEX [IDX_P_出金明細F2] ON [dbo].[P_出金明細F] (
				[企業CD], 
				[店舗CD], 
				[年月日], 
				[経費区分], 
				[科目CD], 
				[食材CD]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_食材]
--****** 更新履歴     : Revision 7.10.2 新規作成
--****** 更新履歴     : Revision 8.9.3 「棚卸旧単価」「棚卸新単価」「棚卸単位」追加
--****** 更新履歴     : Revision 9.2.13 項目16～24を追加・変更
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_食材]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_食材]
		GO

		CREATE TABLE [P_食材] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[企業食材CD]	[Varchar]	(13)	NOT NULL,
			[企業食材名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[企業食材ｶﾅ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[大分類CD]	[Numeric]	(4,0)	DEFAULT 0,
			[仕入先CD]	[Numeric]	(8,0)	DEFAULT 0,
			[新単価開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[店舗旧売価]	[Money]		DEFAULT 0,
			[店舗新売価]	[Money]		DEFAULT 0,
			[単価単位CD]	[Numeric]	(4,0)	DEFAULT 0,
			[単価単位]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[取扱開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[取扱終了日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[科目CD]	[Numeric]	(4,0)	DEFAULT 0,
			[相場品区分]	[Numeric]	(1,0)	DEFAULT 0,
			[棚卸変換倍率]	[Money]		DEFAULT 0,
			[棚卸単位CD]	[Numeric]	(4,0)	DEFAULT 0,
			[棚卸単位]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[調理変換倍率]	[Money]		DEFAULT 0,
			[調理単位CD]	[Numeric]	(4,0)	DEFAULT 0,
			[調理単位]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[発注変換倍率]	[decimal]	(23,15),
			[発注単位CD]	[Numeric]	(4,0)	DEFAULT 0,
			[発注単位]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[消費税率区分] [numeric](1, 0) DEFAULT 1,
			CONSTRAINT [PK_P_食材] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[企業食材CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



--*************************************************************
--****** オブジェクト : テーブル[P_担当業務設定]
--****** 更新履歴     : Revision 7.10.4 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_担当業務設定]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_担当業務設定]
		GO

		CREATE TABLE [P_担当業務設定] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0 )	NOT NULL,
			[社員CD]	[Numeric]	(8,0)	NOT NULL,
			[業務CD]	[Numeric]	(2,0)	NOT NULL,
			[主業務区分]	[Numeric]	(1,0)	DEFAULT 0,
			[応援区分]	[Numeric]	(1,0)	DEFAULT 0,
			CONSTRAINT [PK_P_担当業務設定] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[社員CD],
			[業務CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_P_担当業務設定]
--****** 更新履歴     : Revision 7.10.4 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_P_担当業務設定1' and id = object_id(N'[dbo].[P_担当業務設定]')) 
		drop index [dbo].[P_担当業務設定].[IDX_P_担当業務設定1] 
		GO 

		CREATE INDEX [IDX_P_担当業務設定1] ON [dbo].[P_担当業務設定] (
				[業務CD]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_伝言板]
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_伝言板]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_伝言板]
		GO

		CREATE TABLE [P_伝言板] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[伝言番号]	[Numeric]	(32,0)	NOT NULL,
			[開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[終了日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[伝言詳細]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_伝言板] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[伝言番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_P_伝言版]
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_P_伝言板1' and id = object_id(N'[dbo].[P_伝言板]')) 
		drop index [dbo].[P_伝言板].[IDX_P_伝言板1] 
		GO 

		CREATE INDEX [IDX_P_伝言板1] ON [dbo].[P_伝言板] (
				[開始日], 
				[終了日]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_配布業者]
--****** 更新履歴     : Revision 7.11.1 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_配布業者]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_配布業者]
		GO

		CREATE TABLE [P_配布業者] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[配布業者CD]	[Numeric]	(4,0)	NOT NULL,
			[配布業者名]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_配布業者] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[配布業者CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_店舗管理]
--****** 更新履歴     : Revision 7.11.9 新規作成
--****** 更新履歴     : Revision 9.6.23 項目18～20追加
--****** 更新履歴     : Revision 9.8.31 URLの桁変更　50→100
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_店舗管理]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_店舗管理]
		GO

		CREATE TABLE [P_店舗管理] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[企業名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL DEFAULT 0,
			[店舗名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[消費税率]	[Money]		DEFAULT 0,
			[新消費税開始日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '9999/99/99',
			[新消費税率]	[Money]		DEFAULT 0,
			[電話番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[実績反映件数]	[Numeric]	(3,0)	DEFAULT 10,
			[端数桁]	[Numeric]	(1,0)	DEFAULT 2,
			[端数処理]	[Numeric]	(1,0)	DEFAULT 0,
			[自動更新設定]	[Numeric]	(1,0)	DEFAULT 3,
			[切替時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL DEFAULT '05:00',
			[従業員CD桁]	[Numeric]	(1,0)	DEFAULT 4,
			[問合せ番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL,
			[現伝票番号]	[Numeric]	(9,0)	DEFAULT 0,
			[URL]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL,
			[ｸﾞﾚｰﾒﾆｭｰ初期表示]	[Numeric]	(1,0)	DEFAULT 0,
			[ｸﾞﾚｰﾒﾆｭｰ切替ﾎﾞﾀﾝ]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾄｯﾋﾟﾝｸﾞ適用初期値]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
			[軽減税率開始日] [varchar](10) DEFAULT '9999/99/99',
			[旧軽減税率] [money] DEFAULT 0,
			[新軽減税率] [money] DEFAULT 0,
			[適格請求書発行事業者登録番号] [varchar](14) DEFAULT '',
			[標準税率対象商品取扱区分] [numeric](1, 0) DEFAULT 0,
			CONSTRAINT [PK_P_店舗管理] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO



		INSERT INTO P_店舗管理 (企業CD) VALUES (80098520)


--*************************************************************
--****** オブジェクト : テーブル[P_発注分類]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_発注分類]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_発注分類]
		GO

		CREATE TABLE [P_発注分類] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[発注分類CD]	[Numeric]	(5,0)	NOT NULL,
			[発注分類名称]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[使用区分]	[Numeric]	(1,0)	DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			CONSTRAINT [PK_P_発注分類] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[発注分類CD]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[P_販促ﾁﾗｼ]
--****** 更新履歴     : Revision 7.11.9 新規作成
--****** 更新履歴     : Revision 9.6.23 項目8、9追加
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[P_販促ﾁﾗｼ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [P_販促ﾁﾗｼ]
		GO

		CREATE TABLE [P_販促ﾁﾗｼ] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	DEFAULT 0,
			[販促開始]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[販促終了]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL,
			[ﾁﾗｼ識別番号]	[Numeric]	(8,0)	NOT NULL,
			[ﾁﾗｼ名称]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL,
			[ﾁﾗｼ区分]	[Numeric]	(1,0)	DEFAULT 0,
			[配布区分]	[Numeric]	(1,0)	DEFAULT 0,
			[優先順位]	[Numeric]	(4,0)	DEFAULT 0,
			CONSTRAINT [PK_P_販促ﾁﾗｼ] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[ﾁﾗｼ識別番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_P_販促ﾁﾗｼ]
--****** 更新履歴     : Revision 7.11.9 新規作成
--*************************************************************


		if exists (select * from dbo.sysindexes where name = N'IDX_P_販促ﾁﾗｼ1' and id = object_id(N'[dbo].[P_販促ﾁﾗｼ]')) 
		drop index [dbo].[P_販促ﾁﾗｼ].[IDX_P_販促ﾁﾗｼ1] 
		GO 

		CREATE INDEX [IDX_P_販促ﾁﾗｼ1] ON [dbo].[P_販促ﾁﾗｼ] (
				[企業CD], 
				[販促終了], 
				[ﾁﾗｼ識別番号]
			) ON [PRIMARY]
		GO

		if exists (select * from dbo.sysindexes where name = N'IDX_P_販促ﾁﾗｼ2' and id = object_id(N'[dbo].[P_販促ﾁﾗｼ]')) 
		drop index [dbo].[P_販促ﾁﾗｼ].[IDX_P_販促ﾁﾗｼ2] 
		GO 

		CREATE INDEX [IDX_P_販促ﾁﾗｼ2] ON [dbo].[P_販促ﾁﾗｼ] (
				[企業CD], 
				[販促終了], 
				[ﾁﾗｼ識別番号], 
				[ﾁﾗｼ区分]
			) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[Q_販促計画F]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[Q_販促計画F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [Q_販促計画F]
		GO

		CREATE TABLE [Q_販促計画F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[配布計画CD]	[Numeric]	(8,0)	NOT NULL,
			[地域CD]	[Numeric]	(4,0)	NOT NULL,
			[配布方法区分]	[Numeric]	(2,0)	NOT NULL,
			[ﾁﾗｼ識別CD]	[Numeric]	(8,0)	NOT NULL,
			[予定日]	[Varchar]	(10)	NOT NULL,
			[担当人数]	[Numeric]	(2,0)	DEFAULT 0,
			[配布部数]	[Numeric]	(6,0)	DEFAULT 0,
			[配布担当者CD]	[Numeric]	(8,0)	NOT NULL DEFAULT 0,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[削除日付]	[Varchar]	(19)	NOT NULL,
			CONSTRAINT [PK_Q_販促計画F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[配布計画CD],
			[地域CD],
			[配布方法区分],
			[ﾁﾗｼ識別CD],
			[予定日],
			[配布担当者CD],
			[削除日付]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[Q_販促実績F]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[Q_販促実績F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [Q_販促実績F]
		GO

		CREATE TABLE [Q_販促実績F] (
			[企業CD]	[Numeric]	(8,0)	NOT NULL,
			[店舗CD]	[Numeric]	(4,0)	NOT NULL,
			[配布計画CD]	[Numeric]	(8,0)	NOT NULL,
			[地域CD]	[Numeric]	(8,0)	NOT NULL,
			[配布方法区分]	[Numeric]	(2,0)	NOT NULL,
			[ﾁﾗｼ識別CD]	[Numeric]	(8,0)	NOT NULL,
			[年月日]	[Varchar]	(10)	NOT NULL,
			[配布開始時刻]	[Varchar]	(5)	NOT NULL,
			[配布終了時刻]	[Varchar]	(5)	COLLATE Japanese_CI_AS NULL,
			[配布部数]	[Numeric]	(6,0)	DEFAULT 0,
			[配布担当者CD]	[Numeric]	(8,0)	NOT NULL DEFAULT 0,
			[配布業者名称]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL,
			[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
			[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
			[削除日付]	[Varchar]	(19)	NOT NULL,
			CONSTRAINT [PK_Q_販促実績F] PRIMARY KEY CLUSTERED
			(
			[企業CD],
			[店舗CD],
			[配布計画CD],
			[地域CD],
			[配布方法区分],
			[ﾁﾗｼ識別CD],
			[年月日],
			[配布開始時刻],
			[配布担当者CD],
			[削除日付]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO

--*************************************************************
--****** オブジェクト : テーブル[WP_出店待時間]
--****** 更新履歴     : Revision 7.12.10 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[WP_出店待時間]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [WP_出店待時間]
		GO

		CREATE TABLE [WP_出店待時間] (
			[設定日時]	[Varchar]	(19)	NOT NULL,
			[設定時間]	[Numeric]	(3,0)	DEFAULT 0,
			CONSTRAINT [PK_WP_出店待時間] PRIMARY KEY CLUSTERED
			(
			[設定日時]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[WP_伝票ﾁｪｯｸ]
--****** 更新履歴     : Revision 7.12.7 新規作成
--*************************************************************

		if exists (select * from dbo.sysobjects where id = object_id(N'[WP_伝票ﾁｪｯｸ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
		drop table [WP_伝票ﾁｪｯｸ]
		GO

		CREATE TABLE [WP_伝票ﾁｪｯｸ] (
			[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
			CONSTRAINT [PK_WP_伝票ﾁｪｯｸ] PRIMARY KEY CLUSTERED
			(
			[売上伝票番号]
			) ON [PRIMARY]
		) ON [PRIMARY]
		GO


--*************************************************************
--****** オブジェクト : テーブル[TMP_顧客]
--****** 更新履歴     : Revision 2.1.9 新規作成
--****** 更新履歴     : Revision 2.4.17 項目『店舗CD』追加
--****** 更新履歴     : Revision 7.10.10 項目追加『登録日付』,『地域CD』,『都道府県』,『市区町村』,『町域』,『ﾏﾝｼｮﾝ名』,『号数』,『法人担当者』,『地図情報』,『備考2』。Key項目追加『店舗CD』。『電話番号』桁12→13,『住所』桁50→100,『氏名、カナ氏名』20→40
--****** 更新履歴     : Revision 8.3.5 項目追加『ﾒﾓ2』
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[TMP_顧客]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [TMP_顧客]
GO

CREATE TABLE [TMP_顧客] (
	[企業CD]	[Numeric]	(8,0)	NOT NULL,
	[店舗CD]	[Numeric]	(4,0)	NOT NULL,
	[顧客CD]	[Numeric]	(8,0)	NOT NULL,
	[氏名]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
	[ｶﾅ氏名]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL,
	[性別]	[Numeric]	(1,0)	DEFAULT 0,
	[生年月日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[郵便番号]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[住所]	[Varchar]	(100)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[地域CD]	[Numeric]	(4,0)	DEFAULT 0,
	[都道府県]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[市区町村]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[町域]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[ﾏﾝｼｮﾝ名]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[号数]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[電話番号]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[FAX番号]	[Varchar]	(12)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[携帯電話]	[Varchar]	(13)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[ﾒｰﾙｱﾄﾞﾚｽ]	[Varchar]	(50)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[記念CD]	[Numeric]	(5,0)	DEFAULT 0,
	[記念日]	[Varchar]	(10)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[法人個人区分]	[Numeric]	(1,0)	DEFAULT 0,
	[会社名]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[ｶﾅ会社名]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[肩書]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[部署]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[役職]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[内線]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[顧客区分]	[Numeric]	(1,0)	DEFAULT 0,
	[世帯主区分]	[Numeric]	(1,0)	DEFAULT 0,
	[DM区分]	[Numeric]	(1,0)	DEFAULT 1,
	[担当者CD]	[Numeric]	(8,0)	DEFAULT 0,
	[ﾒﾓ]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[ﾒﾓ2]	[Varchar]	(40)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[登録日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[法人担当者]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[地図情報]	[Varchar]	(20)	COLLATE Japanese_CI_AS NULL DEFAULT '',
	[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
	[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
	CONSTRAINT [PK_TMP_顧客] PRIMARY KEY CLUSTERED
	(
	[企業CD],
	[店舗CD],
	[顧客CD]
	) ON [PRIMARY]
) ON [PRIMARY]
GO


--*************************************************************
--****** オブジェクト : インデックス[IDX_TMP_顧客]
--****** 更新履歴     : Revision 2.1.9 新規作成
--****** 更新履歴     : Revision 2.4.17 項目『店舗CD』追加
--****** 更新履歴     : Revision 7.10.10 項目追加『登録日付』,『地域CD』,『都道府県』,『市区町村』,『町域』,『ﾏﾝｼｮﾝ名』,『号数』,『法人担当者』,『地図情報』,『備考2』。Key項目追加『店舗CD』。『電話番号』桁12→13,『住所』桁50→100,『氏名、カナ氏名』20→40
--****** 更新履歴     : Revision 8.3.5 項目追加『ﾒﾓ2』
--*************************************************************


if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客1' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客1] 
GO 

CREATE INDEX [IDX_TMP_顧客1] ON [dbo].[TMP_顧客] (
		[ｶﾅ氏名], 
		[氏名]
	) ON [PRIMARY]
GO

if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客2' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客2] 
GO 

CREATE INDEX [IDX_TMP_顧客2] ON [dbo].[TMP_顧客] (
		[電話番号]
	) ON [PRIMARY]
GO

if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客3' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客3] 
GO 

CREATE INDEX [IDX_TMP_顧客3] ON [dbo].[TMP_顧客] (
		[郵便番号], 
		[住所], 
		[都道府県], 
		[市区町村], 
		[町域]
	) ON [PRIMARY]
GO

if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客4' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客4] 
GO 

CREATE INDEX [IDX_TMP_顧客4] ON [dbo].[TMP_顧客] (
		[地域CD]
	) ON [PRIMARY]
GO

if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客5' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客5] 
GO 

CREATE INDEX [IDX_TMP_顧客5] ON [dbo].[TMP_顧客] (
		[都道府県], 
		[市区町村]
	) ON [PRIMARY]
GO

if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客6' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客6] 
GO 

CREATE INDEX [IDX_TMP_顧客6] ON [dbo].[TMP_顧客] (
		[市区町村], 
		[町域]
	) ON [PRIMARY]
GO

if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客7' and id = object_id(N'[dbo].[TMP_顧客]')) 
drop index [dbo].[TMP_顧客].[IDX_TMP_顧客7] 
GO 

CREATE INDEX [IDX_TMP_顧客7] ON [dbo].[TMP_顧客] (
		[市区町村], 
		[ﾏﾝｼｮﾝ名]
	) ON [PRIMARY]
GO


--*************************************************************
--****** オブジェクト : テーブル[TMP_顧客ｻﾌﾞ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[TMP_顧客ｻﾌﾞ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [TMP_顧客ｻﾌﾞ]
GO

CREATE TABLE [TMP_顧客ｻﾌﾞ] (
	[企業CD]	[Numeric]	(8,0)	NOT NULL,
	[店舗CD]	[Numeric]	(4,0)	NOT NULL,
	[顧客CD]	[Numeric]	(8,0)	NOT NULL,
	[電話番号]	[Varchar]	(13)	NOT NULL,
	[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
	[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
	CONSTRAINT [PK_TMP_顧客ｻﾌﾞ] PRIMARY KEY CLUSTERED
	(
	[企業CD],
	[店舗CD],
	[顧客CD],
	[電話番号]
	) ON [PRIMARY]
) ON [PRIMARY]
GO



--*************************************************************
--****** オブジェクト : インデックス[IDX_TMP_顧客ｻﾌﾞ]
--****** 更新履歴     : Revision 7.10.2 新規作成
--*************************************************************


if exists (select * from dbo.sysindexes where name = N'IDX_TMP_顧客ｻﾌﾞ1' and id = object_id(N'[dbo].[TMP_顧客ｻﾌﾞ]')) 
drop index [dbo].[TMP_顧客ｻﾌﾞ].[IDX_TMP_顧客ｻﾌﾞ1] 
GO 

CREATE INDEX [IDX_TMP_顧客ｻﾌﾞ1] ON [dbo].[TMP_顧客ｻﾌﾞ] (
		[電話番号]
	) ON [PRIMARY]
GO

--*************************************************************
--****** オブジェクト : テーブル[M_宅配支払区分]
--****** 更新履歴     : Revision 12.11.27 新規作成
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[M_宅配支払区分]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [M_宅配支払区分]
GO

CREATE TABLE [M_宅配支払区分] (
	[企業CD]	[Numeric]	(8,0)	NOT NULL,
	[店舗CD]	[Numeric]	(4,0)	NOT NULL,
	[支払CD]	[Numeric]	(1,0)	NOT NULL DEFAULT 0,
	[支払名称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
	[支払略称]	[Varchar]	(30)	COLLATE Japanese_CI_AS NULL,
	[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL DEFAULT 'Admin',
	[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL DEFAULT REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),
	CONSTRAINT [PK_M_宅配支払区分] PRIMARY KEY CLUSTERED
	(
	[企業CD],
	[店舗CD],
	[支払CD]
	) ON [PRIMARY]
) ON [PRIMARY]
GO

--*************************************************************
--****** オブジェクト : テーブル[A_宅配支払明細F]
--****** 更新履歴     : Revision 12.11.27 新規作成
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[A_宅配支払明細F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [A_宅配支払明細F]
GO
		
CREATE TABLE [A_宅配支払明細F] (
	[企業CD]	[Numeric]	(8,0)	NOT NULL,
	[店舗CD]	[Numeric]	(4,0)	NOT NULL,
	[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
	[売上日]	[Varchar]	(10)	NOT NULL,
	[支払金額0]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額1]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額2]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額3]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額4]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額5]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額6]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額7]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額8]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額9]	[Numeric]	(8,0)	DEFAULT 0,
	[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
	[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
	CONSTRAINT [PK_A_宅配支払明細F] PRIMARY KEY CLUSTERED
	(
	[企業CD],
	[店舗CD],
	[売上伝票番号],
	[売上日]
	) ON [PRIMARY]
) ON [PRIMARY]
GO

--*************************************************************
--****** オブジェクト : テーブル[A_履歴_宅配支払明細F]
--****** 更新履歴     : Revision 12.11.27 新規作成
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[A_履歴_宅配支払明細F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [A_履歴_宅配支払明細F]
GO

CREATE TABLE [A_履歴_宅配支払明細F] (
	[修正日時]	[Varchar]	(19)	NOT NULL,
	[企業CD]	[Numeric]	(8,0)	NOT NULL,
	[店舗CD]	[Numeric]	(4,0)	NOT NULL,
	[売上伝票番号]	[Numeric]	(9,0)	NOT NULL,
	[売上日]	[Varchar]	(10)	NOT NULL,
	[支払金額0]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額1]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額2]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額3]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額4]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額5]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額6]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額7]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額8]	[Numeric]	(8,0)	DEFAULT 0,
	[支払金額9]	[Numeric]	(8,0)	DEFAULT 0,
	[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
	[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
	CONSTRAINT [PK_A_履歴_宅配支払明細F] PRIMARY KEY CLUSTERED
	(
	[修正日時],
	[企業CD],
	[店舗CD],
	[売上伝票番号],
	[売上日]
	) ON [PRIMARY]
) ON [PRIMARY]
GO

--*************************************************************
--****** オブジェクト : テーブル[A_日別売上支払明細F]
--****** 更新履歴     : Revision 3.1.15 新規作成
--****** 更新履歴     : Revision 5.2.2 項目『計21回数』,『計21金額』の追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[A_日別売上支払明細F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [A_日別売上支払明細F]
GO
CREATE TABLE [A_日別売上支払明細F] (
	[企業CD]	[Numeric]	(8,0)	NOT NULL,
	[店舗CD]	[Numeric]	(4,0)	NOT NULL,
	[売上日]	[Varchar]	(10)	NOT NULL,
	[計0回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計0金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計1回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計1金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計2回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計2金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計3回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計3金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計4回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計4金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計5回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計5金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計6回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計6金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計7回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計7金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計8回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計8金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計9回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計9金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計10回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計10金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計11回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計11金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計12回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計12金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計13回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計13金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計14回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計14金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計15回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計15金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計16回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計16金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計17回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計17金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計18回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計18金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計19回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計19金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計20回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計20金額]	[Numeric]	(9,0)	DEFAULT 0,
	[計21回数]	[Numeric]	(6,0)	DEFAULT 0,
	[計21金額]	[Numeric]	(9,0)	DEFAULT 0,
	[ﾕｰｻﾞID]	[Varchar]	(8)	COLLATE Japanese_CI_AS NULL,
	[更新日付]	[Varchar]	(19)	COLLATE Japanese_CI_AS NULL,
	CONSTRAINT [PK_A_日別売上支払明細F] PRIMARY KEY CLUSTERED
	(
	[企業CD],
	[店舗CD],
	[売上日]
	) ON [PRIMARY]
) ON [PRIMARY]
GO


--*************************************************************
--****** オブジェクト : テーブル[NET_基本情報部]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[NET_基本情報部]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [NET_基本情報部]
GO
CREATE TABLE [dbo].[NET_基本情報部](
	[連携元区分] [numeric](1, 0) NOT NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NOT NULL,
	[お客様名称] [varchar](400) NULL,
	[連絡先情報] [varchar](40) NULL,
	[住所] [varchar](510) NOT NULL,
	[ﾋﾞﾙ名] [varchar](510) NULL,
	[注文区分] [varchar](20) NULL,
	[配達時刻] [varchar](30) NULL,
	[支払方法種別] [varchar](20) NULL,
	[請求金額] [numeric](11, 0) NULL DEFAULT ((0)),
	[値引き金額] [numeric](11, 0) NULL DEFAULT ((0)),
	[端数金額] [numeric](11, 0) NULL DEFAULT ((0)),
	[送料金額] [numeric](11, 0) NULL DEFAULT ((0)),
	[ﾎﾟｲﾝﾄ利用数] [numeric](11, 0) NULL DEFAULT ((0)),
	[領収書宛名] [varchar](100) NULL,
	[顧客入力備考] [varchar](4000) NULL,
	[注文時刻] [varchar](30) NULL,
	[お客様名称よみ] [varchar](200) NULL,
	[ﾙｰﾄ番号] [numeric](2, 0) NULL DEFAULT ((0)),
	[送信元端末] [varchar](10) NULL,
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_NET_基本情報部] PRIMARY KEY CLUSTERED 
(
	[連携元区分] ASC,
	[注文ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

--*************************************************************
--****** オブジェクト : テーブル[NET_商品部]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[NET_商品部]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [NET_商品部]
GO
CREATE TABLE [dbo].[NET_商品部](
	[連携元区分] [numeric](1, 0) NOT NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NOT NULL,
	[連番] [numeric](5, 0) NOT NULL DEFAULT ((0)),
	[ﾓｰﾄﾞ] [varchar](30) NULL,
	[注文数量] [numeric](11, 0) NULL DEFAULT ((0)),
	[注文連携ｺｰﾄﾞ] [varchar](20) NULL,
	[単価] [numeric](11, 0) NULL DEFAULT ((0)),
	[商品名称] [varchar](1400) NULL,
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_NET_商品部] PRIMARY KEY CLUSTERED 
(
	[連携元区分] ASC,
	[注文ID] ASC,
	[連番] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

--*************************************************************
--****** オブジェクト : テーブル[NET_注文ｴﾗｰﾃﾞｰﾀ]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[NET_注文ｴﾗｰﾃﾞｰﾀ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [NET_注文ｴﾗｰﾃﾞｰﾀ]
GO
CREATE TABLE [dbo].[NET_注文ｴﾗｰﾃﾞｰﾀ](
	[ID] [numeric](8,0) IDENTITY(1,1) NOT NULL,
	[ｴﾗｰ区分] [numeric](1, 0) NULL DEFAULT ((0)),
	[連携元区分] [numeric](1, 0) NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NULL,
	[連番] [numeric](4, 0) NULL DEFAULT ((0)),
	[商品部連番] [numeric](4, 0) NOT NULL DEFAULT ((0)),
	[項目番号] [numeric](4, 0) NOT NULL DEFAULT ((0)),
	[ｴﾗｰｺｰﾄﾞ] [numeric](3, 0) NULL DEFAULT ((0)),
	[ｴﾗｰ内容] [varchar](100) NULL,
	[ｴﾗｰ詳細] [varchar](1024) NULL,
	[連携済ﾌﾗｸﾞ] [numeric](1, 0) NOT NULL DEFAULT ((0)),
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_NET_注文ｴﾗｰﾃﾞｰﾀ] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

--*************************************************************
--****** オブジェクト : テーブル[NET_注文ﾃﾞｰﾀ]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[NET_注文ﾃﾞｰﾀ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [NET_注文ﾃﾞｰﾀ]
GO
CREATE TABLE [dbo].[NET_注文ﾃﾞｰﾀ](
	[連携元区分] [numeric](1, 0) NOT NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NOT NULL,
	[注文時刻] [varchar](19) NOT NULL,
	[ｽﾃｰﾀｽ] [numeric](1, 0) NULL DEFAULT ((0)),
	[連携ｽﾃｰﾀｽ] [numeric](3, 0) NULL DEFAULT ((0)),
	[取込日時] [varchar](19) NULL,
	[発行日時] [varchar](19) NULL,
	[受付日時] [varchar](19) NULL,
	[配達日時] [varchar](19) NULL,
	[注文ﾃﾞｰﾀ不正ﾌﾗｸﾞ] [numeric](1, 0) NULL DEFAULT ((0)),
	[売上伝票番号] [numeric](9, 0) NULL,
	[ﾒﾝﾃﾅﾝｽ完了ﾌﾗｸﾞ] [numeric](1, 0) NULL DEFAULT ((0)),
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_NET_注文ﾃﾞｰﾀ] PRIMARY KEY CLUSTERED 
(
	[連携元区分] ASC,
	[注文ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

--*************************************************************
--****** オブジェクト : テーブル[NET_店舗管理]
--****** 更新履歴     : Rev 16.9.1 新規作成
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[NET_店舗管理]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [NET_店舗管理]
GO
CREATE TABLE [dbo].[NET_店舗管理](
	[ﾈｯﾄｵｰﾀﾞｰ待ち時間] [numeric](3, 0) NOT NULL CONSTRAINT [DF_NET_店舗管理_ﾈｯﾄｵｰﾀﾞｰ待ち時間]  DEFAULT ((0)),
	[待ち時間最新取得日時] [varchar](19) NOT NULL CONSTRAINT [DF_NET_店舗管理_待ち時間最新取得日時]  DEFAULT (''),
	[注文ﾃﾞｰﾀ最新取得日時] [varchar](19) NOT NULL CONSTRAINT [DF_NET_店舗管理_注文ﾃﾞｰﾀ最新取得日時]  DEFAULT ('')
) ON [PRIMARY]

--初期値投入
insert into [dbo].[NET_店舗管理]
([ﾈｯﾄｵｰﾀﾞｰ待ち時間],[待ち時間最新取得日時],[注文ﾃﾞｰﾀ最新取得日時])
values 
(0,'','')
GO

--*************************************************************
--****** オブジェクト : テーブル[WK_NETｵｰﾀﾞｰ一覧伝票ﾁｪｯｸ]
--****** 更新履歴     : Rev 16.9.1   新規作成
--******              : Rev 19.4.18  連携元区分 追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[WK_NETｵｰﾀﾞｰ一覧伝票ﾁｪｯｸ]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [WK_NETｵｰﾀﾞｰ一覧伝票ﾁｪｯｸ]
GO
CREATE TABLE [dbo].[WK_NETｵｰﾀﾞｰ一覧伝票ﾁｪｯｸ](
	[連携元区分] [numeric](1, 0) NOT NULL,
	[注文ID] [numeric](11, 0) NOT NULL,
 CONSTRAINT [PK_WK_NETｵｰﾀﾞｰ一覧伝票ﾁｪｯｸ] PRIMARY KEY CLUSTERED 
(
	[連携元区分] ASC,
	[注文ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

--*************************************************************
--****** オブジェクト : テーブル[WK_NET宅配支払明細F]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[WK_NET宅配支払明細F]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [WK_NET宅配支払明細F]
GO
CREATE TABLE [dbo].[WK_NET宅配支払明細F](
	[作成日時] [varchar](19) NOT NULL,
	[PC名] [varchar](20) NOT NULL,
	[連携元区分] [numeric](1, 0) NOT NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NOT NULL,
	[売上日] [varchar](10) NOT NULL,
	[支払金額0] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額1] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額2] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額3] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額4] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額5] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額6] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額7] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額8] [numeric](8, 0) NULL DEFAULT ((0)),
	[支払金額9] [numeric](8, 0) NULL DEFAULT ((0)),
	[ﾕｰｻﾞID] [varchar](8) NULL,
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_WK_NET宅配支払明細F] PRIMARY KEY CLUSTERED 
(
	[作成日時] ASC,
	[PC名] ASC,
	[注文ID] ASC,
	[売上日] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


--*************************************************************
--****** オブジェクト : テーブル[WK_NET宅配売上伝票HF]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[WK_NET宅配売上伝票HF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [WK_NET宅配売上伝票HF]
GO
CREATE TABLE [dbo].[WK_NET宅配売上伝票HF](
	[作成日時] [varchar](19) NOT NULL,
	[PC名] [varchar](20) NOT NULL,
	[連携元区分] [numeric](1, 0) NOT NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NULL DEFAULT ((0)),
	[売上日] [varchar](10) NOT NULL,
	[予約区分] [numeric](1, 0) NULL DEFAULT ((0)),
	[予約時間] [varchar](5) NULL,
	[告知時間] [varchar](5) NULL,
	[受付日時] [varchar](16) NULL,
	[出店予定時刻] [varchar](5) NULL,
	[配達予測時刻] [varchar](5) NULL,
	[売上時] [numeric](2, 0) NULL DEFAULT ((0)),
	[売上分] [numeric](2, 0) NULL DEFAULT ((0)),
	[担当者CD] [numeric](8, 0) NULL DEFAULT ((0)),
	[販売区分] [numeric](1, 0) NULL DEFAULT ((0)),
	[合計金額] [numeric](8, 0) NULL DEFAULT ((0)),
	[値引合計] [numeric](6, 0) NULL DEFAULT ((0)),
	[割引合計] [numeric](6, 0) NULL DEFAULT ((0)),
	[内税消費税] [numeric](5, 0) NULL DEFAULT ((0)),
	[消費税] [numeric](5, 0) NULL DEFAULT ((0)),
	[支払区分] [numeric](1, 0) NULL DEFAULT ((0)),
	[ｽﾃｰﾀｽ] [numeric](1, 0) NULL DEFAULT ((0)),
	[取消ﾌﾗｸﾞ] [numeric](1, 0) NULL DEFAULT ((0)),
	[備考1] [varchar](50) NULL,
	[備考2] [varchar](50) NULL,
	[備考3] [varchar](50) NULL,
	[修正回数] [numeric](2, 0) NULL DEFAULT ((0)),
	[伝票発行ﾌﾗｸﾞ] [numeric](1, 0) NULL DEFAULT ((0)),
	[ﾕｰｻﾞID] [varchar](8) NULL,
	[更新日付] [varchar](19) NULL,
	[標準内税消費税] [numeric](5, 0) NULL DEFAULT ((0)),
	[標準消費税] [numeric](5, 0) NULL DEFAULT ((0)),
	[軽減内税消費税] [numeric](5, 0) NULL DEFAULT ((0)),
	[軽減消費税] [numeric](5, 0) NULL DEFAULT ((0)),
 CONSTRAINT [PK_WK_NET宅配売上伝票HF] PRIMARY KEY CLUSTERED 
(
	[作成日時] ASC,
	[PC名] ASC,
	[売上日] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


--*************************************************************
--****** オブジェクト : テーブル[WK_NET宅配売上伝票MF]
--****** 更新履歴     : Rev 16.9.1 新規作成
--******              : Rev 19.4.18  連携元区分 追加
--******              : Revision 19.6.7 軽減税率対応
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[WK_NET宅配売上伝票MF]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [WK_NET宅配売上伝票MF]
GO
CREATE TABLE [dbo].[WK_NET宅配売上伝票MF](
	[作成日時] [varchar](19) NOT NULL,
	[PC名] [varchar](20) NOT NULL,
	[連携元区分] [numeric](1, 0) NOT NULL DEFAULT ((1)),
	[注文ID] [numeric](11, 0) NOT NULL,
	[売上日] [varchar](10) NOT NULL,
	[行番号] [numeric](2, 0) NOT NULL,
	[ｻﾌﾞ行番号] [numeric](2, 0) NOT NULL,
	[ｾｯﾄ区分] [varchar](3) NULL,
	[明細区分] [numeric](1, 0) NULL DEFAULT ((0)),
	[ﾁﾗｼ識別番号] [numeric](8, 0) NULL DEFAULT ((0)),
	[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD] [numeric](4, 0) NULL DEFAULT ((0)),
	[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] [varchar](50) NULL,
	[ﾒﾆｭｰ部門CD] [numeric](4, 0) NULL DEFAULT ((0)),
	[ﾒﾆｭｰ部門名称] [varchar](50) NULL,
	[商品CD] [numeric](8, 0) NULL DEFAULT ((0)),
	[商品名称] [varchar](50) NULL,
	[設定CD1] [numeric](1, 0) NULL DEFAULT ((0)),
	[設定名称1] [varchar](20) NULL,
	[設定CD2] [numeric](1, 0) NULL DEFAULT ((0)),
	[設定名称2] [varchar](20) NULL,
	[設定CD3] [numeric](1, 0) NULL DEFAULT ((0)),
	[ﾄｯﾋﾟﾝｸﾞﾌﾗｸﾞ] [numeric](1, 0) NULL DEFAULT ((9)),
	[売価] [numeric](6, 0) NULL DEFAULT ((0)),
	[値引後売価] [numeric](6, 0) NULL DEFAULT ((0)),
	[値割引CD] [numeric](2, 0) NULL DEFAULT ((0)),
	[値割引割合] [numeric](8, 0) NULL DEFAULT ((0)),
	[数量] [money] NULL DEFAULT ((0)),
	[売価金額] [numeric](10, 0) NULL DEFAULT ((0)),
	[消費税区分] [numeric](1, 0) NULL DEFAULT ((0)),
	[内税消費税] [numeric](5, 0) NULL DEFAULT ((0)),
	[ﾕｰｻﾞID] [varchar](8) NULL,
	[更新日付] [varchar](19) NULL,
	[消費税率区分] [numeric](1, 0) NULL DEFAULT ((0)),
 CONSTRAINT [PK_WK_NET宅配売上伝票MF] PRIMARY KEY CLUSTERED 
(
	[作成日時] ASC,
	[PC名] ASC,
	[連携元区分] ASC,
	[注文ID] ASC,
	[売上日] ASC,
	[行番号] ASC,
	[ｻﾌﾞ行番号] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


--*************************************************************
--****** オブジェクト : テーブル[P_FTP接続情報]
--****** 更新履歴     : Rev 18.11.1 新規作成
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[P_FTP接続情報]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [P_FTP接続情報]
GO
CREATE TABLE [dbo].[P_FTP接続情報](
	[接続ID] [numeric](2, 0) NOT NULL,
	[企業CD] [numeric](8, 0) NOT NULL,
	[店舗CD] [numeric](4, 0) NOT NULL,
	[FTP_IPｱﾄﾞﾚｽ] [varchar](30) NOT NULL,
	[FTP_ﾕｰｻﾞID] [varchar](50) NOT NULL,
	[FTP_ﾊﾟｽﾜｰﾄﾞ] [varchar](50) NOT NULL,
	[FTP_ﾌｫﾙﾀﾞﾊﾟｽ] [varchar](100) NOT NULL,
	[ﾕｰｻﾞID] [varchar](8) NULL,
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_P_FTP接続情報] PRIMARY KEY CLUSTERED 
(
	[接続ID] ASC,
	[企業CD] ASC,
	[店舗CD] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


--*************************************************************
--****** オブジェクト : テーブル[M_連携元]
--****** 更新履歴     : Rev 19.4.18 新規作成
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[M_連携元]') and OBJECTPROPERTY(id, N'IsUserTable') = 1)
drop table [M_連携元]
GO
CREATE TABLE [dbo].[M_連携元](
	[連携元区分] [numeric](1, 0) NOT NULL,
	[連携元名称] [varchar](30) NULL,
	[連携元略称] [varchar](6) NULL,
	[ﾕｰｻﾞID] [varchar](8) NULL,
	[更新日付] [varchar](19) NULL,
 CONSTRAINT [PK_M_連携元] PRIMARY KEY CLUSTERED 
(
	[連携元区分] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



