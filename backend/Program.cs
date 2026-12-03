using Microsoft.EntityFrameworkCore;

var b = WebApplication.CreateBuilder(args);
b.WebHost.UseUrls("http://0.0.0.0:5080");
b.Services.AddDbContext<Db>(o => o.UseSqlite("Data Source=keluarga.db"));
b.Services.AddCors(o => o.AddDefaultPolicy(p => p.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));
var app = b.Build();
app.UseCors();

using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<Db>();
    db.Database.EnsureCreated(); // shortcut: no migrations, add EF migrations when the schema must change on live data
    if (!db.Members.Any())
    {
        db.Members.AddRange(
            new Member { Name = "Ayah", Emoji = "👨" }, new Member { Name = "Ibu", Emoji = "👩" },
            new Member { Name = "Kakak", Emoji = "🧒" }, new Member { Name = "Adik", Emoji = "👧" });
        db.Goals.AddRange(
            new Goal { Title = "Liburan keluarga", Emoji = "🏖️", Target = 5_000_000, Saved = 1_250_000 },
            new Goal { Title = "Dana darurat", Emoji = "🛟", Target = 10_000_000, Saved = 3_200_000 });
        var now = DateTime.Now;
        db.Txns.AddRange(
            new Txn { MemberId = 1, IsIncome = true, Category = "Gaji", Amount = 8_500_000, Note = "Gaji bulanan", Date = now.AddDays(-2) },
            new Txn { MemberId = 2, IsIncome = true, Category = "Usaha", Amount = 1_500_000, Note = "Jualan kue", Date = now.AddDays(-2) },
            new Txn { MemberId = 2, IsIncome = false, Category = "Makan", Amount = 450_000, Note = "Belanja sayur mingguan", Date = now.AddDays(-1) },
            new Txn { MemberId = 1, IsIncome = false, Category = "Listrik & air", Amount = 620_000, Note = "Token listrik", Date = now.AddDays(-1) },
            new Txn { MemberId = 3, IsIncome = false, Category = "Sekolah", Amount = 150_000, Note = "Buku tulis", Date = now },
            new Txn { MemberId = 4, IsIncome = false, Category = "Hiburan", Amount = 50_000, Note = "Es krim", Date = now });
        db.SaveChanges();
    }
}

var api = app.MapGroup("/api");

api.MapGet("/members", (Db db) => db.Members.OrderBy(m => m.Id).ToListAsync());
api.MapPost("/members", async (Db db, Member m) =>
{
    if (string.IsNullOrWhiteSpace(m.Name)) return Results.BadRequest("Nama wajib diisi");
    m.Id = 0; m.Name = m.Name.Trim();
    db.Members.Add(m); await db.SaveChangesAsync();
    return Results.Ok(m);
});
api.MapDelete("/members/{id:int}", async (Db db, int id) =>
{
    if (await db.Txns.AnyAsync(t => t.MemberId == id))
        return Results.BadRequest("Anggota ini masih punya catatan transaksi, hapus transaksinya dulu.");
    await db.Members.Where(m => m.Id == id).ExecuteDeleteAsync();
    return Results.NoContent();
});

api.MapGet("/transactions", (Db db) => db.Txns.OrderByDescending(t => t.Date).ThenByDescending(t => t.Id).ToListAsync());
api.MapPost("/transactions", async (Db db, Txn t) =>
{
    if (t.Amount <= 0) return Results.BadRequest("Jumlah harus lebih dari 0");
    if (string.IsNullOrWhiteSpace(t.Category)) return Results.BadRequest("Pilih kategori dulu");
    if (!await db.Members.AnyAsync(m => m.Id == t.MemberId)) return Results.BadRequest("Anggota tidak ditemukan");
    t.Id = 0; t.Note = t.Note?.Trim() ?? "";
    db.Txns.Add(t); await db.SaveChangesAsync();
    return Results.Ok(t);
});
api.MapDelete("/transactions/{id:int}", async (Db db, int id) =>
{
    await db.Txns.Where(t => t.Id == id).ExecuteDeleteAsync();
    return Results.NoContent();
});

api.MapGet("/goals", (Db db) => db.Goals.OrderBy(g => g.Id).ToListAsync());
api.MapPost("/goals", async (Db db, Goal g) =>
{
    if (string.IsNullOrWhiteSpace(g.Title)) return Results.BadRequest("Nama target wajib diisi");
    if (g.Target <= 0) return Results.BadRequest("Nominal target harus lebih dari 0");
    g.Id = 0; g.Saved = 0; g.Title = g.Title.Trim();
    db.Goals.Add(g); await db.SaveChangesAsync();
    return Results.Ok(g);
});
api.MapPost("/goals/{id:int}/contribute", async (Db db, int id, Contribute c) =>
{
    if (c.Amount <= 0) return Results.BadRequest("Jumlah harus lebih dari 0");
    var g = await db.Goals.FindAsync(id);
    if (g is null) return Results.NotFound();
    g.Saved += c.Amount; await db.SaveChangesAsync();
    return Results.Ok(g);
});
api.MapDelete("/goals/{id:int}", async (Db db, int id) =>
{
    await db.Goals.Where(g => g.Id == id).ExecuteDeleteAsync();
    return Results.NoContent();
});

app.Run();

// Money is whole Rupiah (long): SQLite has no decimal type and Rupiah has no cents.
class Member { public int Id { get; set; } public string Name { get; set; } = ""; public string Emoji { get; set; } = "🙂"; }
class Txn
{
    public int Id { get; set; }
    public int MemberId { get; set; }
    public bool IsIncome { get; set; }
    public string Category { get; set; } = "";
    public long Amount { get; set; }
    public string? Note { get; set; }
    public DateTime Date { get; set; }
}
class Goal { public int Id { get; set; } public string Title { get; set; } = ""; public string Emoji { get; set; } = "🎯"; public long Target { get; set; } public long Saved { get; set; } }
record Contribute(long Amount);
class Db(DbContextOptions<Db> o) : DbContext(o)
{
    public DbSet<Member> Members => Set<Member>();
    public DbSet<Txn> Txns => Set<Txn>();
    public DbSet<Goal> Goals => Set<Goal>();
}
