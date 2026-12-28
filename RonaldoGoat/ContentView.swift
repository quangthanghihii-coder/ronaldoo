import SwiftUI

private let gold = Color(red: 0.91, green: 0.72, blue: 0.38)
private let background = Color(red: 0.035, green: 0.045, blue: 0.065)

struct ContentView: View {
    @StateObject private var store = FootballStore()
    @Environment(\.scenePhase) private var scenePhase
    var body: some View {
        TabView {
            NavigationStack { HomeView(store: store) }.tabItem { Label("Trang chủ", systemImage: "house.fill") }
            NavigationStack { CareerView() }.tabItem { Label("Sự nghiệp", systemImage: "sportscourt.fill") }
            NavigationStack { StatisticsView(store: store) }.tabItem { Label("Thống kê", systemImage: "chart.bar.fill") }
            NavigationStack { ProfileView() }.tabItem { Label("Hồ sơ", systemImage: "person.fill") }
            NavigationStack { SettingsView(store: store) }.tabItem { Label("Cài đặt", systemImage: "gearshape.fill") }
        }
        .tint(gold).preferredColorScheme(.dark)
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            if !store.key.isEmpty { await store.refresh() }
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 300_000_000_000) } catch { return }
                if !store.key.isEmpty { await store.refresh() }
            }
        }
    }
}

struct Page<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View { ScrollView { VStack(alignment: .leading, spacing: 20) { content }.padding(20).frame(maxWidth: 700) }.frame(maxWidth: .infinity).background(background.ignoresSafeArea()) }
}
struct Panel<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View { VStack(alignment: .leading, spacing: 12) { content }.frame(maxWidth: .infinity, alignment: .leading).padding(18).background(LinearGradient(colors: [Color.white.opacity(0.09), Color.white.opacity(0.035)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(LinearGradient(colors: [gold.opacity(0.35), .white.opacity(0.04), gold.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))).shadow(color: gold.opacity(0.055), radius: 16, y: 8).modifier(RevealEffect()) }
}
struct Heading: View {
    let eyebrow: String; let title: String; let subtitle: String
    var body: some View { VStack(alignment: .leading, spacing: 6) { Text(eyebrow.uppercased()).font(.caption.bold()).tracking(2).foregroundStyle(gold); Text(title).font(.system(size: 32, weight: .black, design: .rounded)); Text(subtitle).font(.subheadline).foregroundStyle(.secondary) } }
}
struct StatTile: View {
    let value: String; let name: String
    var body: some View { VStack(alignment: .leading, spacing: 5) { Text(value).font(.title2.bold()).foregroundStyle(gold); Text(name).font(.caption).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading).modifier(RevealEffect()) }
}
struct HomeView: View {
    @ObservedObject var store: FootballStore
    var body: some View {
        Page {
            HStack { Text("RONALDO GOAT").font(.caption.bold()).tracking(3).foregroundStyle(gold); Spacer(); Image(systemName: "sparkle").foregroundStyle(gold) }
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [Color(red: 0.27, green: 0.21, blue: 0.13), Color(red: 0.08, green: 0.09, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                StadiumEffects().allowsHitTesting(false).accessibilityHidden(true)
                Text("7").font(.system(size: 230, weight: .black, design: .rounded)).foregroundStyle(.white.opacity(0.035)).frame(maxWidth: .infinity, alignment: .trailing).offset(y: 20).clipped()
                VStack(alignment: .leading, spacing: 10) {
                    Text("THE GOAT • CR7").font(.caption.bold()).tracking(2).foregroundStyle(gold)
                    Text("CRISTIANO\nRONALDO").font(.system(size: 38, weight: .black, design: .rounded)).lineSpacing(-2)
                    Text("Hành trình của một huyền thoại").font(.subheadline).foregroundStyle(.white.opacity(0.7))
                    HStack(spacing: 8) { Text("BỒ ĐÀO NHA"); Text("•"); Text("TIỀN ĐẠO"); Text("•"); Text("SỐ 7") }.font(.caption2.bold()).tracking(0.6).padding(.top, 8)
                }.padding(22)
            }.frame(height: 270).clipShape(RoundedRectangle(cornerRadius: 24)).overlay(RoundedRectangle(cornerRadius: 24).stroke(gold.opacity(0.38), lineWidth: 1)).shadow(color: gold.opacity(0.15), radius: 24, y: 12).modifier(RevealEffect())
            HStack { StatTile(value: "5", name: "Quả bóng vàng*"); StatTile(value: "5", name: "Champions League*"); StatTile(value: "1985", name: "Năm sinh") }.padding(.vertical, 8)
            Text("* Các mốc được ghi nhận trong nội dung tĩnh của ứng dụng.").font(.caption2).foregroundStyle(.secondary)
            Heading(eyebrow: "Tâm điểm", title: "Cập nhật mùa giải", subtitle: "Thống kê từ nguồn dữ liệu bóng đá")
            if let player = store.player, let season = store.loadedSeason {
                Panel {
                    Text("MÙA \(season)").font(.caption.bold()).foregroundStyle(gold)
                    Text("\(player.statistics.count) dòng thống kê theo giải đấu").font(.headline)
                    Text("Xem chi tiết theo đội và giải trong tab Thống kê.").font(.subheadline).foregroundStyle(.secondary)
                    StatusView(store: store)
                }
            } else {
                Panel { Label("Kết nối dữ liệu", systemImage: "antenna.radiowaves.left.and.right").font(.headline); Text("Nhập API key ở Cài đặt để tải số liệu mới nhất theo mùa giải.").font(.subheadline).foregroundStyle(.secondary); StatusView(store: store) }
            }
            Heading(eyebrow: "Khám phá", title: "Di sản CR7", subtitle: "Từ Madeira đến những sân vận động lớn nhất thế giới")
            Panel { Label("Sự nghiệp đáng nhớ", systemImage: "trophy.fill").foregroundStyle(gold); Text("Khám phá các câu lạc bộ, đội tuyển quốc gia và những danh hiệu nổi bật trong tab Sự nghiệp.").font(.subheadline).foregroundStyle(.secondary) }
        }.toolbar(.hidden, for: .navigationBar)
    }
}
struct StatusView: View {
    @ObservedObject var store: FootballStore
    var body: some View { VStack(alignment: .leading, spacing: 5) {
        if store.loading { Label("Đang tải dữ liệu…", systemImage: "arrow.triangle.2.circlepath") }
        if let updated = store.updated { Label("Lần tải thành công: \(updated.formatted(date: .abbreviated, time: .shortened))", systemImage: "clock") }
        else { Label("Chưa có dữ liệu được tải", systemImage: "clock") }
        if let error = store.error { Text(error).foregroundStyle(.orange) }
    }.font(.caption).foregroundStyle(.secondary) }
}
struct CareerEvent: Identifiable {
    let id: String; let years: String; let title: String; let detail: String; let icon: String
}
private let careerEvents: [CareerEvent] = [
    .init(id: "sporting", years: "2002 — 2003", title: "Sporting CP", detail: "Khởi đầu sự nghiệp chuyên nghiệp tại Bồ Đào Nha sau những năm trưởng thành ở học viện.", icon: "leaf.fill"),
    .init(id: "united1", years: "2003 — 2009", title: "Manchester United", detail: "Phát triển thành ngôi sao hàng đầu, giành Premier League và Champions League; Quả bóng vàng đầu tiên năm 2008.", icon: "flame.fill"),
    .init(id: "real", years: "2009 — 2018", title: "Real Madrid", detail: "Trở thành chân sút vĩ đại của câu lạc bộ và giành bốn chức vô địch Champions League.", icon: "crown.fill"),
    .init(id: "juve", years: "2018 — 2021", title: "Juventus", detail: "Tiếp tục hành trình tại Ý, giành hai chức vô địch Serie A.", icon: "shield.fill"),
    .init(id: "united2", years: "2021 — 2022", title: "Manchester United", detail: "Trở lại Old Trafford cho giai đoạn thứ hai trong sự nghiệp tại câu lạc bộ.", icon: "arrow.uturn.backward"),
    .init(id: "nassr", years: "TỪ 2023", title: "Al Nassr", detail: "Bắt đầu chương tiếp theo trong sự nghiệp tại Saudi Arabia.", icon: "star.fill"),
    .init(id: "portugal", years: "TỪ 2003", title: "Bồ Đào Nha", detail: "Ra mắt đội tuyển quốc gia năm 2003; cùng đội vô địch EURO 2016 và Nations League 2019.", icon: "globe.europe.africa.fill")
]
struct CareerView: View {
    @State private var query = ""
    var filtered: [CareerEvent] { query.isEmpty ? careerEvents : careerEvents.filter { ($0.title + " " + $0.detail + " " + $0.years).localizedCaseInsensitiveContains(query) } }
    var body: some View { Page {
        Heading(eyebrow: "Hành trình", title: "Sự nghiệp", subtitle: "Các chương quan trọng của CR7")
        ForEach(filtered) { item in Panel {
            HStack(alignment: .top, spacing: 14) { Image(systemName: item.icon).font(.title3).foregroundStyle(gold).frame(width: 38, height: 38).background(gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 11)); VStack(alignment: .leading, spacing: 6) { Text(item.years).font(.caption2.bold()).tracking(1).foregroundStyle(gold); Text(item.title).font(.title3.bold()); Text(item.detail).font(.subheadline).foregroundStyle(.secondary) } }
        } }
        if filtered.isEmpty { Text("Không tìm thấy kết quả.").foregroundStyle(.secondary) }
        Heading(eyebrow: "Vinh quang", title: "Danh hiệu nổi bật", subtitle: "Một số cột mốc tiêu biểu")
        Panel { Label("5 Quả bóng vàng", systemImage: "star.fill"); Text("2008 · 2013 · 2014 · 2016 · 2017").font(.caption).foregroundStyle(.secondary); Divider(); Label("5 UEFA Champions League", systemImage: "trophy.fill"); Divider(); Label("EURO 2016 cùng Bồ Đào Nha", systemImage: "flag.fill") }
    }.navigationTitle("Sự nghiệp").navigationBarTitleDisplayMode(.inline).searchable(text: $query, prompt: "Tìm câu lạc bộ hoặc cột mốc") }
}
struct StatisticsView: View {
    @ObservedObject var store: FootballStore
    var body: some View { Page {
        Heading(eyebrow: "Số liệu", title: "Thống kê", subtitle: "Theo từng đội bóng và giải đấu")
        Panel {
            Stepper("Mùa giải: \(store.season)", value: $store.season, in: 2002...2100)
            Button { Task { await store.refresh() } } label: { Label("Tải mùa \(store.season)", systemImage: "arrow.clockwise").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).disabled(store.loading)
            StatusView(store: store)
            if let loadedSeason = store.loadedSeason, loadedSeason != store.season { Text("Đang hiển thị mùa \(loadedSeason), không phải mùa \(store.season). Hãy bấm Tải mùa để cập nhật.").font(.caption).foregroundStyle(.orange) }
        }
        if let player = store.player {
            ForEach(Array(player.statistics.enumerated()), id: \.offset) { _, item in Panel {
                Text(item.league.name.uppercased()).font(.caption.bold()).tracking(1).foregroundStyle(gold)
                Text(item.team.name).font(.title3.bold())
                Text("Mùa \(item.league.season)").font(.caption).foregroundStyle(.secondary)
                Divider()
                HStack(alignment: .top) { StatTile(value: number(item.goals.total), name: "Bàn thắng"); StatTile(value: number(item.goals.assists), name: "Kiến tạo"); StatTile(value: number(item.games.appearences), name: "Số trận"); StatTile(value: number(item.games.minutes), name: "Số phút") }
                if let rating = item.games.rating { Text("Điểm trung bình: \(rating)").font(.caption).foregroundStyle(.secondary) }
            } }
            if player.statistics.isEmpty { Text("Nguồn không trả về thống kê cho mùa này.").foregroundStyle(.secondary) }
        } else { Panel { Label("Chưa có thống kê", systemImage: "chart.bar.xaxis").font(.headline); Text("Nhập API key, chọn mùa giải rồi tải dữ liệu.").font(.subheadline).foregroundStyle(.secondary) } }
        Text("Dữ liệu API-Football có thể trễ hoặc thiếu. Tự cập nhật mỗi 5 phút khi app đang mở. Dấu — nghĩa là nguồn không cung cấp, không phải số 0. Các dòng giải đấu không phải tổng sự nghiệp.").font(.caption).foregroundStyle(.secondary)
    }.navigationTitle("Thống kê").navigationBarTitleDisplayMode(.inline).refreshable { await store.refresh() } }
    func number(_ value: Int?) -> String { value.map(String.init) ?? "—" }
}
struct ProfileView: View {
    var body: some View { Page {
        Heading(eyebrow: "Hồ sơ", title: "Cristiano Ronaldo", subtitle: "Thông tin cá nhân và câu chuyện")
        Panel { row("Tên đầy đủ", "Cristiano Ronaldo dos Santos Aveiro"); row("Ngày sinh", "05/02/1985"); row("Nơi sinh", "Funchal, Madeira, Bồ Đào Nha"); row("Quốc tịch", "Bồ Đào Nha"); row("Vị trí", "Tiền đạo"); row("Chân thuận", "Phải") }
        Heading(eyebrow: "Câu chuyện", title: "Từ Madeira ra thế giới", subtitle: "Hành trình không ngừng tiến lên")
        Panel { Text("Sinh ra tại Funchal trên đảo Madeira, Ronaldo gia nhập hệ thống đào tạo của Sporting trước khi bước lên sân khấu bóng đá thế giới. Qua nhiều giải đấu và nhiều giai đoạn sự nghiệp, anh được biết đến với khả năng ghi bàn, sức bật và tinh thần cạnh tranh.").foregroundStyle(.secondary) }
        Heading(eyebrow: "Tìm hiểu thêm", title: "Nguồn tham khảo", subtitle: "Khám phá thêm từ các tổ chức bóng đá")
        Panel { Link("Hồ sơ tại UEFA", destination: URL(string: "https://www.uefa.com/uefachampionsleague/clubs/players/63706--cristiano-ronaldo/")!); Link("Liên đoàn bóng đá Bồ Đào Nha", destination: URL(string: "https://www.fpf.pt/")!); Link("API-Football", destination: URL(string: "https://www.api-football.com/")!) }
    }.navigationTitle("Hồ sơ").navigationBarTitleDisplayMode(.inline) }
    func row(_ label: String, _ value: String) -> some View { VStack(alignment: .leading, spacing: 4) { Text(label.uppercased()).font(.caption2.bold()).foregroundStyle(gold); Text(value).font(.subheadline); Divider() } }
}
struct SettingsView: View {
    @ObservedObject var store: FootballStore
    @AppStorage("effectsEnabled") private var effectsEnabled = true
    var body: some View { Form {
        Section("Kết nối API-Football") {
            SecureField("API key", text: $store.key).textInputAutocapitalization(.never).autocorrectionDisabled()
            Link("Đăng ký API-Football", destination: URL(string: "https://www.api-football.com/")!)
            Button("Kiểm tra kết nối") { Task { await store.refresh() } }.disabled(store.loading)
            StatusView(store: store)
        } footer: { Text("Khóa lưu trên thiết bị bằng AppStorage và được gửi trực tiếp tới nhà cung cấp. Phù hợp thử nghiệm cá nhân; bản phát hành nên dùng backend quản lý khóa.") }
        Section("Hiệu ứng") { Toggle("Chuyển động và ánh sáng", isOn: $effectsEnabled); Text("Tự giảm chuyển động khi cài đặt Trợ năng của iPhone yêu cầu.").font(.caption).foregroundStyle(.secondary) }
        Section("Giới hạn dữ liệu") { Text("Phạm vi giải đấu, dữ liệu lịch sử, độ trễ và số lần gọi phụ thuộc nhà cung cấp và gói API. Ứng dụng không tự tính tổng bàn thắng sự nghiệp từ dữ liệu thiếu.") }
        Section("Về ứng dụng") { Text("Ronaldo Goat 2.0"); Text("Ứng dụng người hâm mộ, không liên kết chính thức với Cristiano Ronaldo.") }
    }.navigationTitle("Cài đặt") }
}
