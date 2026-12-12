import { useState, useEffect } from "react";
import { ChartGantt } from "lucide-react";

import Box from "../../../components/Box";
import Pill from "../../../components/Pill";

import { getPwebTraffic } from "../../../api/pweb";
import type { PwebTraffic } from "../../../data/pweb";

const Traffic = () => {
    const [trafficData, setTrafficData] = useState<PwebTraffic | null>(null);

    useEffect(() => {
        const fetchData = async () => {
            const data = await getPwebTraffic();
            setTrafficData(data);
        };
        fetchData();
    }, []);

    const calculateChange = (current: number | null, previous: number | null) => {
        if (current === null || previous === null || previous === 0) return null;
        return ((current - previous) / previous) * 100;
    };

    const trafficMetrics = trafficData
        ? [
            {
                label: "Total Unique Visitors",
                current: trafficData.unique_visits_last_30,
                previous: trafficData.unique_visits_previous_30,
            },
            {
                label: "Total Page Views",
                current: trafficData.home_page_views_last_30
                    + trafficData.changelog_page_views_last_30
                    + trafficData.article_page_views_last_30,
                previous: trafficData.home_page_views_previous_30
                    + trafficData.changelog_page_views_previous_30
                    + trafficData.article_page_views_previous_30,
            },
            {
                label: "Total Submissions",
                current: trafficData.contact_submissions_last_30,
                previous: trafficData.contact_submissions_previous_30,
            },
            {
                label: "Avg Session Length",
                current: trafficData.avg_session_length_seconds_last_30,
                previous: trafficData.avg_session_length_seconds_previous_30,
            },
        ].map(({ label, current, previous }) => ({
            label,
            value: current,
            change: calculateChange(current, previous),
        }))
        : [];

    return (
        <Box
            label="Traffic Overview"
            icon={ChartGantt}
            className="p-4 sm:px-5"
        >
            <table className="mt-2 w-full text-sm">
                <caption className="sr-only">Traffic metrics and percentage changes</caption>
                <thead className="sr-only">
                    <tr>
                        <th scope="col">Metric</th>
                        <th scope="col">Value</th>
                        <th scope="col">Change</th>
                    </tr>
                </thead>
                <tbody className="divide-y divide-foam-green/70">
                    {trafficMetrics.map(({ label, value, change }) => (
                        <tr key={label}>
                            <th scope="row" className="w-1/2 wrap-break-word py-3 pr-3 text-left font-normal text-stone-600">
                                {label}
                            </th>
                            <td className="w-1/4 wrap-break-word py-3 pr-2 text-right font-medium text-forest-green tabular-nums">
                                {value}
                            </td>
                            <td className="py-3 text-right">
                                <Pill change={change} />
                            </td>
                        </tr>
                    ))}
                </tbody>
            </table>
        </Box>
    );
};

export default Traffic;
